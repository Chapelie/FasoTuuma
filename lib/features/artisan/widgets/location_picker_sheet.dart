import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:iconsax/iconsax.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_colors.dart';
import '../../../features/home/widgets/map_tile_layer.dart';
import '../../../models/geocoded_address.dart';
import '../../../services/location_service.dart';
import '../../../widgets/ux_helpers.dart';

/// Sélection d'un point sur la carte avec remplissage d'adresse automatique.
Future<LocationPickResult?> showLocationPickerSheet(
  BuildContext context, {
  LatLng? initial,
}) async {
  return showModalBottomSheet<LocationPickResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _LocationPickerSheet(initial: initial),
  );
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet({this.initial});

  final LatLng? initial;

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  late final MapController _mapCtrl;
  late LatLng _point;
  GeocodedAddress? _address;
  bool _loadingGps = false;
  bool _loadingAddress = false;

  @override
  void initState() {
    super.initState();
    _mapCtrl = MapController();
    _point = widget.initial ?? LocationService.defaultCenter;
    _resolveAddress(_point);
  }

  Future<void> _resolveAddress(LatLng point) async {
    setState(() => _loadingAddress = true);
    final address = await LocationService.reverseGeocodeDetail(point);
    if (!mounted) return;
    setState(() {
      _loadingAddress = false;
      _address = address;
    });
  }

  void _setPoint(LatLng point) {
    setState(() => _point = point);
    _resolveAddress(point);
  }

  Future<void> _useMyLocation() async {
    setState(() => _loadingGps = true);
    final result = await LocationService.getCurrentLocation();
    if (!mounted) return;
    setState(() => _loadingGps = false);
    if (result.location != null) {
      _setPoint(result.location!.position);
      _mapCtrl.move(_point, 15);
    } else {
      AppSnackBar.info(context, 'Position indisponible. Placez le point manuellement.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final addressLabel = _address?.shortLabel;

    return Container(
      height: MediaQuery.sizeOf(context).height * 0.78,
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: width * 0.03),
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(width * 0.05, width * 0.04, width * 0.05, 0),
            child: Text(
              'Position sur la carte',
              style: TextStyle(
                fontSize: width * 0.045,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(width * 0.05, width * 0.015, width * 0.05, width * 0.02),
            child: Text(
              'Touchez la carte pour placer votre commerce. L\'adresse se remplit automatiquement.',
              style: TextStyle(
                fontSize: width * 0.032,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          if (_loadingAddress)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              child: LinearProgressIndicator(
                minHeight: 2,
                color: AppColors.primaryGreen,
              ),
            )
          else if (addressLabel != null && addressLabel.isNotEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(width * 0.05, 0, width * 0.05, width * 0.02),
              child: Container(
                padding: EdgeInsets.all(width * 0.03),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Iconsax.location, color: AppColors.primaryGreen, size: 20),
                    SizedBox(width: width * 0.025),
                    Expanded(
                      child: Text(
                        addressLabel,
                        style: TextStyle(
                          fontSize: width * 0.031,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: width * 0.05),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: FlutterMap(
                  mapController: _mapCtrl,
                  options: MapOptions(
                    initialCenter: _point,
                    initialZoom: 14,
                    minZoom: 5,
                    maxZoom: 18,
                    onTap: (_, point) => _setPoint(point),
                  ),
                  children: [
                    ...buildMapLayers(context),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _point,
                          width: 44,
                          height: 44,
                          child: const Icon(
                            Iconsax.location,
                            color: AppColors.primaryGreen,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              width * 0.05,
              width * 0.03,
              width * 0.05,
              bottom + width * 0.03,
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _loadingGps ? null : _useMyLocation,
                    icon: _loadingGps
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Iconsax.gps),
                    label: const Text('Ma position'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreen,
                      side: const BorderSide(color: AppColors.primaryGreen),
                      padding: EdgeInsets.symmetric(vertical: width * 0.032),
                    ),
                  ),
                ),
                SizedBox(width: width * 0.03),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(
                      context,
                      LocationPickResult(position: _point, address: _address),
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: AppColors.white,
                      padding: EdgeInsets.symmetric(vertical: width * 0.032),
                    ),
                    child: const Text('Confirmer'),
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
