import 'package:flutter/material.dart';

class Business {
  const Business({
    this.id,
    required this.name,
    required this.category,
    required this.location,
    required this.status,
    required this.imageUrl,
    this.phone = '',
    this.description = '',
    this.artisanId,
    this.isDraft = false,
    this.latitude,
    this.longitude,
    this.categoryId,
    this.categorySlug = '',
    this.sector = '',
    this.street = '',
    this.addressDescription = '',
    this.fallbackColor = const Color(0xFF37474F),
    this.fallbackIcon = Icons.store,
  });

  final int? id;
  final String name;
  final String category;
  final String location;
  final String status;
  final String imageUrl;
  final String phone;
  final String description;
  final int? artisanId;
  final bool isDraft;
  final double? latitude;
  final double? longitude;
  final int? categoryId;
  final String categorySlug;
  final String sector;
  final String street;
  final String addressDescription;
  final Color fallbackColor;
  final IconData fallbackIcon;

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'location': location,
        'status': status,
        'is_draft': isDraft ? 1 : 0,
        'image_url': imageUrl,
        'phone': phone,
        'description': description,
        'artisan_id': artisanId,
        'latitude': latitude,
        'longitude': longitude,
        'category_id': categoryId,
        'category_slug': categorySlug,
        'sector': sector,
        'street': street,
        'address_description': addressDescription,
        'fallback_color': fallbackColor.toARGB32(),
        'fallback_icon': fallbackIcon.codePoint,
      };

  factory Business.fromMap(Map<String, Object?> map) => Business(
        id: map['id'] as int?,
        name: map['name'] as String,
        category: map['category'] as String,
        location: map['location'] as String,
        status: map['status'] as String,
        isDraft: (map['is_draft'] as int) == 1,
        imageUrl: map['image_url'] as String,
        phone: map['phone'] as String? ?? '',
        description: map['description'] as String? ?? '',
        artisanId: map['artisan_id'] as int?,
        latitude: (map['latitude'] as num?)?.toDouble(),
        longitude: (map['longitude'] as num?)?.toDouble(),
        categoryId: map['category_id'] as int?,
        categorySlug: map['category_slug'] as String? ?? '',
        sector: map['sector'] as String? ?? '',
        street: map['street'] as String? ?? '',
        addressDescription: map['address_description'] as String? ?? '',
        fallbackColor: Color(map['fallback_color'] as int),
        fallbackIcon: IconData(
          map['fallback_icon'] as int,
          fontFamily: 'MaterialIcons',
        ),
      );

  Business copyWith({
    int? id,
    String? name,
    String? category,
    String? location,
    String? status,
    String? imageUrl,
    String? phone,
    String? description,
    int? artisanId,
    bool? isDraft,
    double? latitude,
    double? longitude,
    int? categoryId,
    String? categorySlug,
    String? sector,
    String? street,
    String? addressDescription,
    Color? fallbackColor,
    IconData? fallbackIcon,
  }) =>
      Business(
        id: id ?? this.id,
        name: name ?? this.name,
        category: category ?? this.category,
        location: location ?? this.location,
        status: status ?? this.status,
        imageUrl: imageUrl ?? this.imageUrl,
        phone: phone ?? this.phone,
        description: description ?? this.description,
        artisanId: artisanId ?? this.artisanId,
        isDraft: isDraft ?? this.isDraft,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        categoryId: categoryId ?? this.categoryId,
        categorySlug: categorySlug ?? this.categorySlug,
        sector: sector ?? this.sector,
        street: street ?? this.street,
        addressDescription: addressDescription ?? this.addressDescription,
        fallbackColor: fallbackColor ?? this.fallbackColor,
        fallbackIcon: fallbackIcon ?? this.fallbackIcon,
      );
}

class Review {
  const Review({
    this.id,
    required this.userName,
    required this.timeAgo,
    required this.businessName,
    required this.rating,
    required this.comment,
    required this.avatarUrl,
    this.avatarColor = const Color(0xFF1565C0),
  });

  final int? id;
  final String userName;
  final String timeAgo;
  final String businessName;
  final double rating;
  final String comment;
  final String avatarUrl;
  final Color avatarColor;

  Map<String, Object?> toMap() => {
        'id': id,
        'user_name': userName,
        'time_ago': timeAgo,
        'business_name': businessName,
        'rating': rating,
        'comment': comment,
        'avatar_url': avatarUrl,
        'avatar_color': avatarColor.toARGB32(),
      };

  factory Review.fromMap(Map<String, Object?> map) => Review(
        id: map['id'] as int?,
        userName: map['user_name'] as String,
        timeAgo: map['time_ago'] as String,
        businessName: map['business_name'] as String,
        rating: (map['rating'] as num).toDouble(),
        comment: map['comment'] as String,
        avatarUrl: map['avatar_url'] as String,
        avatarColor: Color(map['avatar_color'] as int),
      );
}
