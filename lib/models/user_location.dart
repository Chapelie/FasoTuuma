import 'package:latlong2/latlong.dart';

enum LocationAccessStatus {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
}

class UserLocationData {
  const UserLocationData({
    required this.position,
    this.address,
    this.locality,
  });

  final LatLng position;
  final String? address;
  final String? locality;

  String get displayLabel =>
      locality ?? address ?? 'Position actuelle';
}
