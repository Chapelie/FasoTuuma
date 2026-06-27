import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/geocoded_address.dart';
import '../models/user_location.dart';

class LocationService {
  static const defaultCenter = LatLng(12.3714, -1.5197);

  /// Vérifie l'état actuel sans afficher de dialogue système.
  static Future<LocationAccessStatus> checkAccess() async {
    return _guard(() async {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationAccessStatus.serviceDisabled;
      }

      final permission = await Geolocator.checkPermission();
      return _mapPermission(permission);
    }, fallback: LocationAccessStatus.denied);
  }

  /// Demande la permission de localisation (dialogue système natif).
  static Future<LocationAccessStatus> requestPermission() async {
    return _guard(() async {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return LocationAccessStatus.serviceDisabled;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      return _mapPermission(permission);
    }, fallback: LocationAccessStatus.denied);
  }

  /// Récupère la position GPS + adresse via geocoding.
  static Future<({UserLocationData? location, LocationAccessStatus status})>
      getCurrentLocation() async {
    return _guard(() async {
      final access = await requestPermission();
      if (access != LocationAccessStatus.granted) {
        return (location: null, status: access);
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 12),
        ),
      );

      final point = LatLng(position.latitude, position.longitude);
      final geocoded = await _reverseGeocode(point);

      return (
        location: UserLocationData(
          position: point,
          address: geocoded?.address,
          locality: geocoded?.locality,
        ),
        status: LocationAccessStatus.granted,
      );
    }, fallback: (location: null, status: LocationAccessStatus.denied));
  }

  /// Convertit des coordonnées en adresse lisible.
  static Future<String?> getAddressFrom(LatLng point) async {
    final result = await reverseGeocodeDetail(point);
    return result?.formatted ?? result?.shortLabel;
  }

  /// Géocodage inverse détaillé (quartier, secteur, rue).
  static Future<GeocodedAddress?> reverseGeocodeDetail(LatLng point) async {
    return _guard(() async {
      final placemarks = await placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      if (placemarks.isEmpty) return null;

      final place = placemarks.first;
      final city = _firstNonEmpty([
            place.locality,
            place.administrativeArea,
          ]) ??
          'Ouagadougou';

      final district = _firstNonEmpty([
        place.subLocality,
        place.name,
        if (place.locality != null &&
            place.locality!.isNotEmpty &&
            place.locality != city)
          place.locality,
      ]);

      final streetParts = <String>[
        if (place.thoroughfare != null && place.thoroughfare!.isNotEmpty)
          place.thoroughfare!,
        if (place.subThoroughfare != null && place.subThoroughfare!.isNotEmpty)
          place.subThoroughfare!,
      ];

      final sector = _firstNonEmpty([
        place.subAdministrativeArea,
        if (district != null &&
            place.locality != null &&
            place.locality!.isNotEmpty &&
            place.locality != city)
          place.locality,
      ]);

      final formattedParts = <String>[
        ...streetParts,
        if (district != null && district.isNotEmpty) district,
        if (sector != null &&
            sector.isNotEmpty &&
            sector != district &&
            sector != city)
          sector,
        city,
      ];

      return GeocodedAddress(
        city: city,
        district: district,
        sector: sector,
        street: streetParts.isEmpty ? null : streetParts.join(' '),
        formatted: formattedParts.isEmpty ? null : formattedParts.join(', '),
      );
    }, fallback: null);
  }

  static String? _firstNonEmpty(Iterable<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  /// Convertit une adresse ou un quartier en coordonnées.
  static Future<LatLng?> getCoordinatesFromAddress(String address) async {
    return _guard(() async {
      final locations = await locationFromAddress(address);
      if (locations.isEmpty) return null;
      final loc = locations.first;
      return LatLng(loc.latitude, loc.longitude);
    }, fallback: null);
  }

  static Future<void> openAppSettings() async {
    await _guard(() => Geolocator.openAppSettings(), fallback: null);
  }

  static Future<void> openLocationSettings() async {
    await _guard(() => Geolocator.openLocationSettings(), fallback: null);
  }

  static Future<LatLng?> getCurrentPosition() async {
    final result = await getCurrentLocation();
    return result.location?.position;
  }

  static LocationAccessStatus _mapPermission(LocationPermission permission) {
    return switch (permission) {
      LocationPermission.always ||
      LocationPermission.whileInUse =>
        LocationAccessStatus.granted,
      LocationPermission.deniedForever => LocationAccessStatus.deniedForever,
      LocationPermission.denied => LocationAccessStatus.denied,
      LocationPermission.unableToDetermine => LocationAccessStatus.denied,
    };
  }

  static Future<({String? address, String? locality})?> _reverseGeocode(
    LatLng point,
  ) async {
    return _guard(() async {
      final placemarks = await placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      if (placemarks.isEmpty) return null;

      final place = placemarks.first;
      final localityParts = <String>[
        if (place.subLocality != null && place.subLocality!.isNotEmpty)
          place.subLocality!,
        if (place.locality != null && place.locality!.isNotEmpty)
          place.locality!,
      ];

      final addressParts = <String>[
        ...localityParts,
        if (place.administrativeArea != null &&
            place.administrativeArea!.isNotEmpty)
          place.administrativeArea!,
        if (place.country != null && place.country!.isNotEmpty) place.country!,
      ];

      return (
        address: addressParts.isEmpty ? null : addressParts.join(', '),
        locality: localityParts.isEmpty ? null : localityParts.join(', '),
      );
    }, fallback: null);
  }

  /// Protège les appels natifs (geolocator/geocoding) contre les crashs
  /// après hot restart ou plugin non enregistré.
  static Future<T> _guard<T>(
    Future<T> Function() action, {
    required T fallback,
  }) async {
    try {
      return await action();
    } on MissingPluginException catch (e) {
      debugPrint('LocationService: plugin natif indisponible — $e');
      debugPrint(
        'Relancez l\'app avec « flutter run » (pas hot restart) '
        'après ajout de geolocator/geocoding.',
      );
      return fallback;
    } on PlatformException catch (e) {
      debugPrint('LocationService: erreur plateforme — ${e.message}');
      return fallback;
    } catch (e) {
      debugPrint('LocationService: $e');
      return fallback;
    }
  }
}
