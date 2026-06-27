import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../core/theme/app_colors.dart';
import '../../services/voice_intent_service.dart';
import '../../widgets/header_pattern_background.dart';
import '../../widgets/shared_ui.dart';

/// Écran de chargement de la recherche vocale locale.
class AiModelLoadingScreen extends StatelessWidget {
  const AiModelLoadingScreen({
    super.key,
    required this.service,
    this.onSkip,
    this.onRetry,
  });

  final VoiceIntentService service;
  final VoidCallback? onSkip;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final progress = service.loadProgress.clamp(0.0, 1.0);
    final percent = (progress * 100).round();
    final isError = service.phase == AiLoadPhase.error;

    return Scaffold(
      body: HeaderPatternBackground(
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: width * 0.08),
            child: Column(
              children: [
                SizedBox(height: width * 0.08),
                const AppLogo(size: 80),
                SizedBox(height: width * 0.035),
                const AppTitleText(fontSize: 22),
                SizedBox(height: width * 0.02),
                Text(
                  'Préparation de la recherche vocale',
                  style: TextStyle(
                    fontSize: width * 0.034,
                    color: AppColors.white.withValues(alpha: 0.9),
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: width * 0.06),
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(width * 0.05),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            service.statusLabel,
                            style: TextStyle(
                              fontSize: width * 0.038,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: width * 0.045),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: service.isLoading ? progress : 1,
                              minHeight: 10,
                              backgroundColor: AppColors.lightGreen,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                          SizedBox(height: width * 0.02),
                          Text(
                            '$percent %',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: width * 0.032,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryGreen,
                            ),
                          ),
                          SizedBox(height: width * 0.05),
                          _LoadStep(
                            width: width,
                            label: 'Moteur vocal',
                            done: _stepDone(AiLoadPhase.initRuntime),
                            active: service.phase == AiLoadPhase.initRuntime,
                          ),
                          _LoadStep(
                            width: width,
                            label: 'Catégories locales',
                            done: _stepDone(AiLoadPhase.preparingIntents),
                            active:
                                service.phase == AiLoadPhase.preparingIntents,
                          ),
                          _LoadStep(
                            width: width,
                            label: 'Prêt à écouter',
                            done: service.isReady,
                            active: false,
                          ),
                          SizedBox(height: width * 0.05),
                          Text(
                            '100 % hors-ligne · données SQLite locales.\n'
                            'Aucun téléchargement requis.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: width * 0.028,
                              color: AppColors.textMuted,
                              height: 1.45,
                            ),
                          ),
                          if (isError && service.loadError != null) ...[
                            SizedBox(height: width * 0.04),
                            Text(
                              service.loadError!,
                              textAlign: TextAlign.center,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: width * 0.027,
                                color: Colors.red.shade700,
                              ),
                            ),
                          ],
                          if (isError && onRetry != null) ...[
                            SizedBox(height: width * 0.04),
                            FilledButton.icon(
                              onPressed: onRetry,
                              icon: const Icon(Iconsax.refresh),
                              label: const Text('Réessayer'),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primaryGreen,
                                padding: EdgeInsets.symmetric(
                                  vertical: width * 0.032,
                                ),
                              ),
                            ),
                          ],
                          if (isError && onSkip != null) ...[
                            SizedBox(height: width * 0.02),
                            TextButton(
                              onPressed: onSkip,
                              child: Text(
                                'Continuer quand même',
                                style: TextStyle(
                                  color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.w600,
                                  fontSize: width * 0.032,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(height: width * 0.06),
              ],
            ),
          ),
        ),
      ),
    );
  }

  bool _stepDone(AiLoadPhase step) {
    const order = [
      AiLoadPhase.initRuntime,
      AiLoadPhase.preparingIntents,
      AiLoadPhase.ready,
    ];
    final current = order.indexOf(service.phase);
    final target = order.indexOf(step);
    if (current < 0 || target < 0) return false;
    return current > target || service.isReady;
  }
}

class _LoadStep extends StatelessWidget {
  const _LoadStep({
    required this.width,
    required this.label,
    required this.done,
    required this.active,
  });

  final double width;
  final String label;
  final bool done;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final color = done
        ? AppColors.primaryGreen
        : active
            ? AppColors.accentYellow
            : AppColors.textMuted;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: width * 0.014),
      child: Row(
        children: [
          Icon(
            done
                ? Iconsax.tick_circle
                : active
                    ? Iconsax.cpu
                    : Iconsax.record_circle,
            color: color,
            size: width * 0.05,
          ),
          SizedBox(width: width * 0.03),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: width * 0.032,
                fontWeight: active || done ? FontWeight.w600 : FontWeight.w500,
                color: done || active
                    ? AppColors.textPrimary
                    : AppColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
