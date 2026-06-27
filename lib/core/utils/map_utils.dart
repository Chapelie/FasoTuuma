import 'package:flutter/painting.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../models/artisan.dart';
import '../../services/location_service.dart';

bool isValidLatLng(LatLng point) {
  return point.latitude.isFinite &&
      point.longitude.isFinite &&
      point.latitude >= -90 &&
      point.latitude <= 90 &&
      point.longitude >= -180 &&
      point.longitude <= 180;
}

LatLng? sanitizeLatLng(LatLng? point) {
  if (point == null || !isValidLatLng(point)) return null;
  return point;
}

List<Artisan> artisansWithValidPosition(List<Artisan> artisans) {
  return artisans.where((a) => isValidLatLng(a.position)).toList();
}

List<LatLng> collectMapPoints({
  required List<Artisan> artisans,
  LatLng? userPosition,
}) {
  final points = artisansWithValidPosition(artisans)
      .map((a) => a.position)
      .toList();
  final user = sanitizeLatLng(userPosition);
  if (user != null) {
    points.add(user);
  }
  return points;
}

bool _mapHasLayout(MapController controller) {
  final size = controller.camera.nonRotatedSize;
  return size.width > 0 && size.height > 0;
}

void scheduleMapFit(VoidCallback fit) {
  SchedulerBinding.instance.addPostFrameCallback((_) => fit());
}

void fitMapToPoints(
  MapController controller, {
  required List<LatLng> points,
  EdgeInsets padding = const EdgeInsets.all(48),
  double maxZoom = 15,
  double minZoom = 10,
}) {
  final valid = points.where(isValidLatLng).toList();
  if (valid.isEmpty) {
    centerMapOn(controller, LocationService.defaultCenter, zoom: 13);
    return;
  }
  if (!_mapHasLayout(controller)) {
    scheduleMapFit(
      () => fitMapToPoints(
        controller,
        points: valid,
        padding: padding,
        maxZoom: maxZoom,
        minZoom: minZoom,
      ),
    );
    return;
  }
  if (valid.length == 1) {
    centerMapOn(controller, valid.first, zoom: maxZoom);
    return;
  }

  controller.fitCamera(
    CameraFit.coordinates(
      coordinates: valid,
      padding: padding,
      maxZoom: maxZoom,
      minZoom: minZoom,
    ),
  );

  if (!isValidLatLng(controller.camera.center)) {
    centerMapOn(controller, valid.first, zoom: maxZoom);
  }
}

void fitMapToArtisans(
  MapController controller, {
  required List<Artisan> artisans,
  LatLng? userPosition,
  EdgeInsets padding = const EdgeInsets.all(48),
  double maxZoom = 15,
  double minZoom = 10,
}) {
  fitMapToPoints(
    controller,
    points: collectMapPoints(
      artisans: artisans,
      userPosition: userPosition,
    ),
    padding: padding,
    maxZoom: maxZoom,
    minZoom: minZoom,
  );
}

void centerMapOn(
  MapController controller,
  LatLng point, {
  double zoom = 15,
}) {
  if (!isValidLatLng(point) || !zoom.isFinite || zoom <= 0) return;
  if (!_mapHasLayout(controller)) {
    scheduleMapFit(() => centerMapOn(controller, point, zoom: zoom));
    return;
  }
  controller.move(point, zoom);
}
