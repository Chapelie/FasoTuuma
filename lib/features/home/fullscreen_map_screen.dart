import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/geo_utils.dart';
import '../../../core/utils/map_utils.dart';
import '../../../models/artisan.dart';
import '../../../models/user_location.dart';
import '../../../services/location_service.dart';
import '../../../widgets/location_access_dialog.dart';
import '../../../widgets/ux_helpers.dart';
import 'artisan_detail_screen.dart';
import 'widgets/app_map.dart';
import 'widgets/artisan_map_preview_sheet.dart';
import 'widgets/map_controls.dart';

class FullscreenMapScreen extends StatefulWidget {
  const FullscreenMapScreen({
    super.key,
    required this.artisans,
    this.initialUserLocation,
    this.aroundMeActive = false,
    this.mapTitle,
    this.focusArtisan,
  });

  final List<Artisan> artisans;
  final UserLocationData? initialUserLocation;
  final bool aroundMeActive;
  final String? mapTitle;
  final Artisan? focusArtisan;

  @override
  State<FullscreenMapScreen> createState() => _FullscreenMapScreenState();
}

class _FullscreenMapScreenState extends State<FullscreenMapScreen> {
  late final MapController _controller;
  UserLocationData? _userLocation;
  bool _aroundMeActive = false;
  bool _loadingLocation = false;
  Artisan? _selectedArtisan;
  bool _mapReady = false;

  @override
  void initState() {
    super.initState();
    _controller = MapController();
    _userLocation = widget.initialUserLocation;
    _aroundMeActive =
        widget.aroundMeActive || widget.initialUserLocation != null;
    _selectedArtisan = widget.focusArtisan;
  }

  List<Artisan> get _displayArtisans {
    final artisans = widget.artisans;
    if (_aroundMeActive && _userLocation != null) {
      return sortArtisansByDistance(artisans, _userLocation!.position);
    }
    return artisans;
  }

  void _onMapReady() {
    _mapReady = true;
    scheduleMapFit(() {
      if (!mounted) return;
      final focus = widget.focusArtisan ?? _selectedArtisan;
      if (focus != null && isValidLatLng(focus.position)) {
        centerMapOn(_controller, focus.position, zoom: 15);
      } else {
        _fitAllMarkers();
      }
    });
  }

  void _fitAllMarkers() {
    if (!_mapReady) return;
    fitMapToArtisans(
      _controller,
      artisans: _displayArtisans,
      userPosition: sanitizeLatLng(_userLocation?.position),
      padding: EdgeInsets.fromLTRB(
        48,
        120,
        48,
        _selectedArtisan != null ? 280 : 200,
      ),
      maxZoom: 15,
    );
  }

  void _selectArtisan(Artisan artisan) {
    if (!isValidLatLng(artisan.position)) return;
    AppHaptics.light();
    setState(() => _selectedArtisan = artisan);
    centerMapOn(_controller, artisan.position, zoom: 15.5);
  }

  void _clearSelection() {
    if (_selectedArtisan == null) return;
    setState(() => _selectedArtisan = null);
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
      fitMapToArtisans(
        _controller,
        artisans: _displayArtisans,
        userPosition: sanitizeLatLng(result.location!.position),
        padding: const EdgeInsets.fromLTRB(48, 120, 48, 200),
        maxZoom: 14.5,
      );
      AppSnackBar.success(
        context,
        'Autour de vous : ${result.location!.displayLabel}',
      );
    } else {
      AppSnackBar.error(context, locationStatusMessage(result.status));
      if (result.status == LocationAccessStatus.deniedForever ||
          result.status == LocationAccessStatus.serviceDisabled) {
        await showLocationAccessDialog(context, status: result.status);
      }
    }
  }

  void _recenterUser() {
    final position = sanitizeLatLng(_userLocation?.position);
    if (position == null) {
      _handleAroundMe();
      return;
    }
    centerMapOn(_controller, position, zoom: 14.5);
  }

  void _openDetail(Artisan artisan) {
    if (artisan.id == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ArtisanDetailScreen(artisanId: artisan.id!),
      ),
    );
  }

  String _distanceLabel(Artisan artisan) {
    return distanceLabelFor(artisan, _userLocation?.position);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final artisans = _displayArtisans;
    final selected = _selectedArtisan;

    return Scaffold(
      backgroundColor: const Color(0xFFE8EEF2),
      body: Stack(
        fit: StackFit.expand,
        children: [
          AppMap(
            controller: _controller,
            artisans: artisans,
            userPosition: sanitizeLatLng(_userLocation?.position),
            selectedArtisanId: selected?.id,
            interactive: true,
            showAroundMeRadius: _aroundMeActive,
            onMapReady: _onMapReady,
            onMapTap: _clearSelection,
            onArtisanTap: _selectArtisan,
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(width * 0.041),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _MapCircleButton(
                        icon: Iconsax.arrow_left,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                      const Spacer(),
                      _AroundMeButton(
                        active: _aroundMeActive,
                        loading: _loadingLocation,
                        label: _aroundMeActive && _userLocation != null
                            ? _userLocation!.displayLabel
                            : 'Autour de moi',
                        onTap: _handleAroundMe,
                      ),
                    ],
                  ),
                  SizedBox(height: width * 0.025),
                  Row(
                    children: [
                      if (widget.mapTitle != null)
                        Material(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          elevation: 2,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: width * 0.035,
                              vertical: width * 0.018,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Iconsax.location,
                                  color: AppColors.primaryGreen,
                                  size: width * 0.042,
                                ),
                                SizedBox(width: width * 0.015),
                                Text(
                                  widget.mapTitle!,
                                  style: TextStyle(
                                    fontSize: width * 0.031,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (widget.mapTitle != null)
                        SizedBox(width: width * 0.02),
                      Material(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(20),
                        elevation: 2,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: width * 0.035,
                            vertical: width * 0.018,
                          ),
                          child: Text(
                            '${artisans.length} artisan${artisans.length > 1 ? 's' : ''}',
                            style: TextStyle(
                              fontSize: width * 0.031,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            right: width * 0.041,
            bottom: selected != null ? width * 0.72 : width * 0.34,
            child: MapFloatingControls(
              showRecenter: true,
              onRecenterUser: _recenterUser,
              onFitAll: _fitAllMarkers,
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (selected != null)
                  ArtisanMapPreviewSheet(
                    artisan: selected,
                    distanceLabel: _distanceLabel(selected),
                    onDetail: () => _openDetail(selected),
                    onClose: _clearSelection,
                  ),
                Container(
                  color: selected != null
                      ? AppColors.white
                      : AppColors.white.withValues(alpha: 0.95),
                  padding: EdgeInsets.only(
                    top: selected != null ? width * 0.02 : width * 0.03,
                    bottom: MediaQuery.paddingOf(context).bottom + width * 0.02,
                  ),
                  child: MapArtisanCarousel(
                    artisans: artisans,
                    selectedId: selected?.id,
                    distanceLabelFor: _distanceLabel,
                    onArtisanTap: _selectArtisan,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapCircleButton extends StatelessWidget {
  const _MapCircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final size = width * 0.11;

    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: AppColors.primaryGreen, size: width * 0.05),
        ),
      ),
    );
  }
}

class _AroundMeButton extends StatelessWidget {
  const _AroundMeButton({
    required this.active,
    required this.loading,
    required this.label,
    required this.onTap,
  });

  final bool active;
  final bool loading;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Material(
      color: active ? AppColors.primaryGreen : AppColors.white,
      borderRadius: BorderRadius.circular(24),
      elevation: 3,
      child: InkWell(
        onTap: loading ? null : onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.04,
            vertical: width * 0.022,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (loading)
                SizedBox(
                  width: width * 0.042,
                  height: width * 0.042,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: active ? AppColors.white : AppColors.primaryGreen,
                  ),
                )
              else
                Icon(
                  Iconsax.gps,
                  color: active ? AppColors.white : AppColors.primaryGreen,
                  size: width * 0.042,
                ),
              SizedBox(width: width * 0.015),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: width * 0.032,
                    fontWeight: FontWeight.w600,
                    color: active ? AppColors.white : AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
