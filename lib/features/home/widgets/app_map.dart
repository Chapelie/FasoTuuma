import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/map_utils.dart';
import '../../../models/artisan.dart';
import '../../../services/location_service.dart';
import 'artisan_map_marker.dart';
import 'map_tile_layer.dart';

class AppMap extends StatelessWidget {
  const AppMap({
    super.key,
    required this.controller,
    required this.artisans,
    this.userPosition,
    this.selectedArtisanId,
    this.interactive = false,
    this.showAroundMeRadius = false,
    this.onMapReady,
    this.onMapTap,
    this.onArtisanTap,
  });

  final MapController controller;
  final List<Artisan> artisans;
  final LatLng? userPosition;
  final int? selectedArtisanId;
  final bool interactive;
  final bool showAroundMeRadius;
  final VoidCallback? onMapReady;
  final VoidCallback? onMapTap;
  final ValueChanged<Artisan>? onArtisanTap;

  static const _aroundMeRadiusMeters = 1500.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final safeUserPosition = sanitizeLatLng(userPosition);
    final mappableArtisans = artisansWithValidPosition(artisans);
    final center = safeUserPosition ?? LocationService.defaultCenter;
    final zoom = safeUserPosition != null ? 14.5 : 13.0;

    return SizedBox.expand(
      child: Stack(
        fit: StackFit.expand,
        children: [
          FlutterMap(
            mapController: controller,
            options: MapOptions(
              initialCenter: center,
              initialZoom: zoom,
              minZoom: 5,
              maxZoom: 18,
              keepAlive: true,
              backgroundColor: const Color(0xFFE8EEF2),
              interactionOptions: InteractionOptions(
                flags: interactive ? InteractiveFlag.all : InteractiveFlag.none,
              ),
              onMapReady: onMapReady,
              onTap: onMapTap == null ? null : (_, _) => onMapTap!(),
            ),
            children: [
              ...buildMapLayers(context),
              if (showAroundMeRadius && safeUserPosition != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: safeUserPosition,
                      radius: _aroundMeRadiusMeters,
                      useRadiusInMeter: true,
                      color: AppColors.primaryGreen.withValues(alpha: 0.12),
                      borderColor:
                          AppColors.primaryGreen.withValues(alpha: 0.35),
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: [
                  if (safeUserPosition != null)
                    Marker(
                      point: safeUserPosition,
                      width: 60,
                      height: 60,
                      child: _UserLocationMarker(size: width * 0.08),
                    ),
                  ...mappableArtisans.map(
                    (artisan) {
                      final selected = artisan.id == selectedArtisanId;
                      return Marker(
                        point: artisan.position,
                        width: selected ? 56 : 48,
                        height: selected ? 68 : 58,
                        alignment: Alignment.topCenter,
                        child: ArtisanMapMarker(
                          artisan: artisan,
                          selected: selected,
                          onTap: onArtisanTap == null
                              ? null
                              : () => onArtisanTap!(artisan),
                        ),
                      );
                    },
                  ),
                ],
              ),
              if (interactive && mapAttribution != null) mapAttribution!,
            ],
          ),
        ],
      ),
    );
  }
}

class _UserLocationMarker extends StatelessWidget {
  const _UserLocationMarker({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: size * 2.2,
          height: size * 2.2,
          decoration: BoxDecoration(
            color: AppColors.mapUserBlue.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: size * 0.55,
          height: size * 0.55,
          decoration: const BoxDecoration(
            color: AppColors.mapUserBlue,
            shape: BoxShape.circle,
            border: Border.fromBorderSide(
              BorderSide(color: AppColors.white, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}
