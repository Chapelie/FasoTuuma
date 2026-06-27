import 'package:latlong2/latlong.dart';

import '../../models/artisan.dart';

const _distance = Distance();

String formatDistance(double meters) {
  if (meters < 1000) {
    return '${meters.round()} m';
  }
  return '${(meters / 1000).toStringAsFixed(1)} km';
}

double distanceInMeters(LatLng from, LatLng to) {
  return _distance.as(LengthUnit.Meter, from, to);
}

List<Artisan> sortArtisansByDistance(List<Artisan> artisans, LatLng from) {
  final sorted = List<Artisan>.from(artisans);
  sorted.sort(
    (a, b) => distanceInMeters(from, a.position)
        .compareTo(distanceInMeters(from, b.position)),
  );
  return sorted;
}

String distanceLabelFor(Artisan artisan, LatLng? from) {
  if (from == null) return artisan.distance;
  return formatDistance(distanceInMeters(from, artisan.position));
}
