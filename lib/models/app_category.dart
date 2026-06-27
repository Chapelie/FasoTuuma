import 'package:flutter/material.dart';

import 'package:doni/core/constants/category_assets.dart';

/// Catégorie API (`GET /api/categories`).
class AppCategory {
  const AppCategory({
    required this.id,
    required this.name,
    required this.slug,
    this.parentId,
  });

  final int id;
  final String name;
  final String slug;
  final int? parentId;

  bool get isRoot => parentId == null;

  String get label => name;

  IconData get icon => CategoryAssets.iconForSlug(slug);

  Color get color => CategoryAssets.colorForSlug(slug);

  factory AppCategory.fromJson(Map<String, dynamic> json) => AppCategory(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? '',
        slug: json['slug'] as String? ?? '',
        parentId: (json['parentId'] as num?)?.toInt(),
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'slug': slug,
        'parent_id': parentId,
      };

  factory AppCategory.fromMap(Map<String, Object?> map) => AppCategory(
        id: map['id'] as int,
        name: map['name'] as String,
        slug: map['slug'] as String,
        parentId: map['parent_id'] as int?,
      );

  static const all = AppCategory(id: 0, name: 'Tous', slug: '');

  static List<AppCategory> withAllRoots(List<AppCategory> categories) => [
        all,
        ...CategoryAssets.roots(categories),
      ];
}
