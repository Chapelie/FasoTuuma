import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/performance/list_memo.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/map_utils.dart';
import '../../../models/artisan.dart';
import '../../../models/user_location.dart';
import '../../../services/location_service.dart';
import '../../../widgets/location_access_dialog.dart';
import '../../../widgets/ux_helpers.dart';
import '../fullscreen_map_screen.dart';
import 'app_map.dart';

class MapSection extends StatefulWidget {
  const MapSection({
    super.key,
    required this.artisans,
    this.mapArtisans,
    this.onAroundMeChanged,
    this.userLocation,
    this.selectedArtisanId,
    this.onArtisanTap,
  });

  /// Artisans affichés sur la carte (tous par défaut).
  final List<Artisan> artisans;

  /// Liste filtrée pour le cadrage — si vide, on garde tous les artisans visibles.
  final List<Artisan>? mapArtisans;
  final UserLocationData? userLocation;
  final int? selectedArtisanId;
  final void Function(bool active, UserLocationData? location)? onAroundMeChanged;
  final void Function(Artisan artisan)? onArtisanTap;

  @override
  State<MapSection> createState() => _MapSectionState();
}

class _MapSectionState extends State<MapSection>
    with AutomaticKeepAliveClientMixin {
  final _controller = MapController();
  UserLocationData? _userLocation;
  bool _aroundMeActive = false;
  bool _loadingLocation = false;
  bool _mapReady = false;

  List<Artisan> get _mapArtisans {
    final visible = widget.mapArtisans ?? widget.artisans;
    return visible.isEmpty ? widget.artisans : visible;
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _userLocation = widget.userLocation;
    _aroundMeActive = widget.userLocation != null;
  }

  @override
  void didUpdateWidget(MapSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.userLocation != oldWidget.userLocation) {
      _userLocation = widget.userLocation;
      _aroundMeActive = widget.userLocation != null;
    }
    if (_mapReady) {
      final artisansChanged =
          !sameArtisanLists(widget.artisans, oldWidget.artisans);
      final mapArtisansChanged = widget.mapArtisans != oldWidget.mapArtisans &&
          (widget.mapArtisans == null ||
              oldWidget.mapArtisans == null ||
              !sameArtisanLists(
                widget.mapArtisans!,
                oldWidget.mapArtisans!,
              ));
      if (artisansChanged || mapArtisansChanged) {
        _fitMapToArtisans();
      }
    }
    if (widget.selectedArtisanId != oldWidget.selectedArtisanId &&
        widget.selectedArtisanId != null &&
        _mapReady) {
      _fitMapToArtisans();
    }
  }

  void _fitMapToArtisans() {
    scheduleMapFit(() {
      if (!mounted || !_mapReady) return;
      fitMapToArtisans(
        _controller,
        artisans: _mapArtisans,
        userPosition: sanitizeLatLng(_userLocation?.position),
        padding: const EdgeInsets.all(56),
        maxZoom: 14,
      );
    });
  }

  Future<void> _handleAroundMe() async {
    if (_loadingLocation) return;
    setState(() => _loadingLocation = true);

    final result = await LocationService.getCurrentLocation();
    if (!mounted) return;

    setState(() {
      _loadingLocation = false;
      if (result.location != null) {
        _userLocation = result.location;
        _aroundMeActive = true;
      }
    });

    if (result.location != null) {
      final position = sanitizeLatLng(result.location!.position);
      if (position != null && _mapReady) {
        fitMapToArtisans(
          _controller,
          artisans: _mapArtisans,
          userPosition: position,
          padding: const EdgeInsets.all(56),
          maxZoom: 14.5,
        );
      }
      widget.onAroundMeChanged?.call(true, result.location);
      AppSnackBar.success(
        context,
        'Autour de vous : ${result.location!.displayLabel}',
      );
    } else {
      widget.onAroundMeChanged?.call(false, null);
      AppSnackBar.error(context, locationStatusMessage(result.status));
      if (result.status == LocationAccessStatus.deniedForever ||
          result.status == LocationAccessStatus.serviceDisabled) {
        await showLocationAccessDialog(context, status: result.status);
      }
    }
  }

  void _openFullscreenMap() {
    AppHaptics.light();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => FullscreenMapScreen(
          artisans: _mapArtisans,
          initialUserLocation: _userLocation,
          aroundMeActive: _aroundMeActive,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final width = MediaQuery.sizeOf(context).width;
    final mapHeight = width * 0.52;

    return Padding(
      padding: EdgeInsets.only(top: width * 0.02),
      child: SizedBox(
        height: mapHeight,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AppMap(
              key: const PageStorageKey<String>('home_map'),
              controller: _controller,
              artisans: _mapArtisans,
              userPosition: _userLocation?.position,
              selectedArtisanId: widget.selectedArtisanId,
              showAroundMeRadius: _aroundMeActive,
              onMapReady: () {
                _mapReady = true;
                _fitMapToArtisans();
              },
              onArtisanTap: widget.onArtisanTap,
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: _openFullscreenMap,
              ),
            ),
            Positioned(
              top: 12,
              left: 0,
              right: 0,
              child: Center(
                child: Material(
                  color: _aroundMeActive
                      ? AppColors.primaryGreen
                      : AppColors.white,
                  borderRadius: BorderRadius.circular(24),
                  elevation: 2,
                  child: InkWell(
                    onTap: _loadingLocation ? null : _handleAroundMe,
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.04,
                        vertical: width * 0.022,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_loadingLocation)
                            SizedBox(
                              width: width * 0.042,
                              height: width * 0.042,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: _aroundMeActive
                                    ? AppColors.white
                                    : AppColors.primaryGreen,
                              ),
                            )
                          else
                            Icon(
                              Iconsax.gps,
                              color: _aroundMeActive
                                  ? AppColors.white
                                  : AppColors.primaryGreen,
                              size: width * 0.042,
                            ),
                          SizedBox(width: width * 0.015),
                          Flexible(
                            child: Text(
                              _aroundMeActive && _userLocation != null
                                  ? _userLocation!.displayLabel
                                  : 'Autour de moi',
                              style: TextStyle(
                                fontSize: width * 0.032,
                                fontWeight: FontWeight.w600,
                                color: _aroundMeActive
                                    ? AppColors.white
                                    : AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              right: 12,
              child: Material(
                color: AppColors.white,
                shape: const CircleBorder(),
                elevation: 2,
                child: InkWell(
                  onTap: _openFullscreenMap,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: width * 0.1,
                    height: width * 0.1,
                    child: Icon(
                      Iconsax.maximize_4,
                      color: AppColors.primaryGreen,
                      size: width * 0.05,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
