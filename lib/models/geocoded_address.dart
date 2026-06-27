import 'package:latlong2/latlong.dart';

/// Adresse décomposée issue du géocodage inverse.
class GeocodedAddress {
  const GeocodedAddress({
    required this.city,
    this.district,
    this.sector,
    this.street,
    this.formatted,
  });

  final String city;
  final String? district;
  final String? sector;
  final String? street;
  final String? formatted;

  String get shortLabel {
    final parts = <String>[
      if (street != null && street!.isNotEmpty) street!,
      if (district != null && district!.isNotEmpty) district!,
      if (city.isNotEmpty) city,
    ];
    return parts.isEmpty ? (formatted ?? '') : parts.join(', ');
  }
}

/// Résultat de la sélection sur la carte (position + adresse).
class LocationPickResult {
  const LocationPickResult({
    required this.position,
    this.address,
  });

  final LatLng position;
  final GeocodedAddress? address;
}
