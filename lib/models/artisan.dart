import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'metier_service.dart';

class Artisan {
  const Artisan({
    this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.reviewCount,
    required this.distance,
    required this.location,
    required this.latitude,
    required this.longitude,
    required this.imageUrl,
    this.phone = '',
    this.description = '',
    this.addressDescription = '',
    this.hoursSummary = '',
    this.galleryUrls = const [],
    this.isActive = true,
    this.services = const [],
    this.fallbackColor = const Color(0xFF455A64),
    this.fallbackIcon = Icons.store,
  });

  final int? id;
  final String name;
  final String category;
  final double rating;
  final int reviewCount;
  final String distance;
  final String location;
  final double latitude;
  final double longitude;
  final String imageUrl;
  final String phone;
  final String description;
  final String addressDescription;
  final String hoursSummary;
  final List<String> galleryUrls;
  final bool isActive;
  final List<MetierService> services;
  final Color fallbackColor;
  final IconData fallbackIcon;

  LatLng get position => LatLng(latitude, longitude);

  /// Colonnes SQLite (`artisans`) — sans listes imbriquées.
  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'rating': rating,
        'review_count': reviewCount,
        'distance': distance,
        'location': location,
        'latitude': latitude,
        'longitude': longitude,
        'image_url': imageUrl,
        'phone': phone,
        'description': description,
        'address_description': addressDescription,
        'hours_summary': hoursSummary,
        'is_active': isActive ? 1 : 0,
        'fallback_color': fallbackColor.toARGB32(),
        'fallback_icon': fallbackIcon.codePoint,
      };

  /// Sérialisation JSON cache (`cache_entries`) — inclut les prestations.
  Map<String, Object?> toCacheMap() => {
        ...toMap(),
        if (galleryUrls.isNotEmpty) 'gallery_urls': galleryUrls,
        if (services.isNotEmpty)
          'services': services.map((s) => s.toMap()).toList(),
      };

  static List<String> _galleryFromMap(Map<String, Object?> map) {
    final raw = map['gallery_urls'];
    if (raw is! List) return const [];
    return raw.map((e) => e.toString()).where((u) => u.isNotEmpty).toList();
  }

  static List<MetierService> _servicesFromMap(Map<String, Object?> map) {
    final raw = map['services'] ?? map['services_json'];
    if (raw is! List) return const [];
    return raw
        .whereType<Map>()
        .map((m) => MetierService.fromMap(Map<String, Object?>.from(m)))
        .toList();
  }

  factory Artisan.fromMap(Map<String, Object?> map) {
    return Artisan(
        id: map['id'] as int?,
        name: map['name'] as String,
        category: map['category'] as String,
        rating: (map['rating'] as num).toDouble(),
        reviewCount: map['review_count'] as int,
        distance: map['distance'] as String,
        location: map['location'] as String,
        latitude: (map['latitude'] as num).toDouble(),
        longitude: (map['longitude'] as num).toDouble(),
        imageUrl: map['image_url'] as String,
        phone: map['phone'] as String? ?? '',
        description: map['description'] as String? ?? '',
        addressDescription: map['address_description'] as String? ?? '',
        hoursSummary: map['hours_summary'] as String? ?? '',
        galleryUrls: _galleryFromMap(map),
        isActive: (map['is_active'] as int?) != 0,
        services: _servicesFromMap(map),
        fallbackColor: Color(map['fallback_color'] as int),
        fallbackIcon: IconData(
          map['fallback_icon'] as int,
          fontFamily: 'MaterialIcons',
        ),
      );
  }

  Artisan copyWith({
    int? id,
    String? name,
    String? category,
    double? rating,
    int? reviewCount,
    String? distance,
    String? location,
    double? latitude,
    double? longitude,
    String? imageUrl,
    String? phone,
    String? description,
    String? addressDescription,
    String? hoursSummary,
    List<String>? galleryUrls,
    bool? isActive,
    List<MetierService>? services,
    Color? fallbackColor,
    IconData? fallbackIcon,
  }) =>
      Artisan(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        rating: rating ?? this.rating,
        reviewCount: reviewCount ?? this.reviewCount,
        distance: distance ?? this.distance,
        location: location ?? this.location,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        imageUrl: imageUrl ?? this.imageUrl,
        phone: phone ?? this.phone,
        description: description ?? this.description,
        addressDescription: addressDescription ?? this.addressDescription,
        hoursSummary: hoursSummary ?? this.hoursSummary,
        galleryUrls: galleryUrls ?? this.galleryUrls,
        isActive: isActive ?? this.isActive,
        services: services ?? this.services,
        fallbackColor: fallbackColor ?? this.fallbackColor,
        fallbackIcon: fallbackIcon ?? this.fallbackIcon,
      );
}
