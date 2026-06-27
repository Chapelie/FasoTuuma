import 'dart:async';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/geo_utils.dart';
import '../../models/artisan.dart';
import '../../services/intent_catalog.dart';
import '../../services/location_service.dart';
import '../../services/voice_intent_service.dart';
import '../../state/app_state.dart';
import '../../widgets/favorite_artisan_card.dart';
import '../../widgets/shared_ui.dart';
import '../../widgets/ux_helpers.dart';
import '../client/widgets/client_page_header.dart';
import '../home/artisan_detail_screen.dart';

class VoiceIntentScreen extends StatefulWidget {
  const VoiceIntentScreen({super.key});

  @override
  State<VoiceIntentScreen> createState() => VoiceIntentScreenState();
}

class VoiceIntentScreenState extends State<VoiceIntentScreen> {
  static const _maxVisibleResults = 20;

  final _speech = SpeechToText();
  final _intentService = VoiceIntentService.instance;

  bool _speechReady = false;
  bool _listening = false;
  bool _processing = false;
  String _heardText = '';
  VoiceIntentMatch? _lastMatch;
  List<Artisan> _results = const [];
  LatLng? _userPosition;
  String? _statusMessage;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    _userPosition = await LocationService.getCurrentPosition() ??
        LocationService.defaultCenter;

    if (!_intentService.isReady && !_intentService.isLoading) {
      unawaited(_intentService.init());
    }

    await _initSpeech();
  }

  Future<void> _initSpeech() async {
    if (_speechReady) return;

    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          if (mounted) setState(() => _listening = false);
        }
      },
      onError: (error) {
        if (!mounted) return;
        setState(() {
          _listening = false;
          _statusMessage = error.errorMsg;
        });
      },
    );
    if (!mounted) return;
    setState(() {
      _speechReady = available;
      if (!available) {
        _statusMessage = 'Reconnaissance vocale indisponible sur cet appareil.';
      }
    });
  }

  Future<void> startListening() async {
    if (!_speechReady || _listening || _processing) return;

    setState(() {
      _heardText = '';
      _lastMatch = null;
      _results = const [];
      _statusMessage = null;
      _listening = true;
    });

    await _speech.listen(
      onResult: (result) {
        if (!mounted) return;
        setState(() => _heardText = result.recognizedWords);
        if (result.finalResult) {
          _onSpeechFinished(result.recognizedWords);
        }
      },
      listenOptions: SpeechListenOptions(
        localeId: 'fr_FR',
        listenMode: ListenMode.confirmation,
      ),
    );
    AppHaptics.light();
  }

  Future<void> _onSpeechFinished(String text) async {
    await _speech.stop();
    if (!mounted) return;

    setState(() {
      _listening = false;
      _processing = true;
    });

    final match = _intentService.isReady ? _intentService.match(text) : null;
    final state = context.read<AppState>();
    List<Artisan> results;
    try {
      results = await state.searchByVoice(text, intent: match);
    } catch (_) {
      results = const [];
    }

    if (!mounted) return;
    setState(() {
      _processing = false;
      _lastMatch = match;
      _results = results;
      if (results.isEmpty) {
        _statusMessage = match == null
            ? 'Aucun commerce trouvé. Essayez « plombier » ou « coiffeur ».'
            : 'Aucun ${IntentCatalog.categoryForIntent(match.intentId) ?? 'commerce'} près de vous.';
      } else {
        _statusMessage = null;
      }
    });

    if (results.isNotEmpty) AppHaptics.light();
  }

  Future<void> stopListening() async {
    await _speech.stop();
    if (mounted) setState(() => _listening = false);
  }

  void _openDetail(Artisan artisan) {
    if (artisan.id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArtisanDetailScreen(artisanId: artisan.id!),
      ),
    );
  }

  @override
  void dispose() {
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _buildVoiceContent(context);

  Widget _buildVoiceContent(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final visibleResults = _results.take(_maxVisibleResults).toList();

    return ClientSubPageLayout(
      title: 'Parler',
      subtitle: 'Recherche vocale · résultats via le serveur',
      onRefresh: () async {
        _userPosition = await LocationService.getCurrentPosition() ??
            LocationService.defaultCenter;
        if (!mounted) return;
        await context.read<AppState>().refresh();
        if (!mounted) return;
        if (_heardText.isNotEmpty) {
          _onSpeechFinished(_heardText);
        } else {
          setState(() {});
        }
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: width * 0.04),
          Center(
            child: GestureDetector(
              onTap: _listening ? stopListening : startListening,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: width * 0.38,
                height: width * 0.38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _listening
                      ? AppColors.primaryGreen
                      : AppColors.lightGreen,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryGreen.withValues(alpha: 0.25),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: _processing
                    ? const Padding(
                        padding: EdgeInsets.all(28),
                        child: CircularProgressIndicator(
                          color: AppColors.white,
                          strokeWidth: 3,
                        ),
                      )
                    : Icon(
                        _listening ? Iconsax.stop : Iconsax.microphone_2,
                        size: width * 0.14,
                        color: _listening
                            ? AppColors.white
                            : AppColors.primaryGreen,
                      ),
              ),
            ),
          ),
          SizedBox(height: width * 0.03),
          Text(
            _listening
                ? 'Dites ce que vous cherchez…'
                : _speechReady
                    ? 'Ex. « Je cherche un plombier »'
                    : 'Microphone indisponible',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: width * 0.038,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: width * 0.05),
          if (_heardText.isNotEmpty)
            _ResultCard(
              title: 'Vous avez dit',
              value: _heardText,
              icon: Iconsax.message_text,
            ),
          if (_lastMatch != null) ...[
            SizedBox(height: width * 0.03),
            _ResultCard(
              title: 'Compris comme',
              value: _lastMatch!.label,
              icon: Iconsax.flash_1,
              trailing: Text(
                '${(_lastMatch!.score * 100).round()} %',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryGreen,
                  fontSize: width * 0.035,
                ),
              ),
            ),
          ],
          if (_statusMessage != null) ...[
            SizedBox(height: width * 0.03),
            _InfoCard(
              icon: Iconsax.warning_2,
              title: _statusMessage!,
              subtitle: '',
              color: AppColors.textMuted,
            ),
          ],
          if (visibleResults.isNotEmpty) ...[
            SizedBox(height: width * 0.05),
            SectionHeader(
              title: _userPosition != null
                  ? '${_results.length} commerce${_results.length > 1 ? 's' : ''} · triés par distance'
                  : '${_results.length} commerce${_results.length > 1 ? 's' : ''} trouvé${_results.length > 1 ? 's' : ''}',
            ),
            if (_results.length > _maxVisibleResults) ...[
              SizedBox(height: width * 0.015),
              Text(
                'Affichage des $_maxVisibleResults premiers résultats',
                style: TextStyle(
                  fontSize: width * 0.028,
                  color: AppColors.textMuted,
                ),
              ),
            ],
            SizedBox(height: width * 0.025),
            ...visibleResults.map(
              (artisan) => FavoriteArtisanCard(
                artisan: artisan,
                distanceLabel: distanceLabelFor(artisan, _userPosition),
                onTap: () => _openDetail(artisan),
              ),
            ),
          ],
          SizedBox(height: width * 0.05),
          Text(
            'Essayer',
            style: TextStyle(
              fontSize: width * 0.034,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: width * 0.025),
          Wrap(
            spacing: width * 0.02,
            runSpacing: width * 0.02,
            children: IntentCatalog.intents.map((intent) {
              return ActionChip(
                label: Text(intent.label),
                onPressed: _listening || _processing
                    ? null
                    : () {
                        AppHaptics.selection();
                        _onSpeechFinished(intent.phrases.first);
                      },
                backgroundColor: AppColors.lightGreen,
                labelStyle: TextStyle(
                  color: AppColors.primaryGreen,
                  fontSize: width * 0.028,
                  fontWeight: FontWeight.w600,
                ),
                side: BorderSide.none,
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({
    required this.title,
    required this.value,
    required this.icon,
    this.trailing,
  });

  final String title;
  final String value;
  final IconData icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Container(
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightGreen),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primaryGreen, size: width * 0.055),
          SizedBox(width: width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: width * 0.028,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: width * 0.01),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: width * 0.036,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Container(
      padding: EdgeInsets.all(width * 0.035),
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: width * 0.05),
          SizedBox(width: width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: width * 0.032,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  SizedBox(height: width * 0.008),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: width * 0.028,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
