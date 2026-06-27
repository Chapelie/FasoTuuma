import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../models/app_category.dart';

/// Icônes / couleurs pour les catégories API (`/api/categories`).
abstract final class CategoryAssets {
  CategoryAssets._();

  static IconData iconForSlug(String slug) {
    if (slug.isEmpty) return Iconsax.element_3;
    final root = slug.contains('-') ? slug.split('-').first : slug;
    return switch (root) {
      'mecanique' || 'mecanicien' || 'vulcanisateur' => Iconsax.setting_2,
      'couture' || 'couturier' || 'brodeur' || 'cordonnier' => Iconsax.scissor,
      'construction' || 'macon' || 'plombier' || 'electricien' || 'peintre' ||
      'carreleur' =>
        Iconsax.building_4,
      'bois' || 'menuisier' || 'ebeniste' => Iconsax.box_1,
      'metal' || 'soudeur' || 'ferronnier' => Iconsax.mask,
      'beaute' || 'coiffeur' || 'estheticienne' => Iconsax.scissor5,
      'alimentation' || 'boulanger' || 'restaurateur' || 'boucher' =>
        Iconsax.coffee,
      'electronique' || 'reparateur' || 'frigoriste' => Iconsax.flash_1,
      'transport' || 'taxi' || 'livreur' => Iconsax.car,
      'artisanat' => Iconsax.brush_1,
      _ => Iconsax.shop,
    };
  }

  static Color colorForSlug(String slug) {
    if (slug.isEmpty) return const Color(0xFF455A64);
    final root = slug.contains('-') ? slug.split('-').first : slug;
    return switch (root) {
      'mecanique' || 'mecanicien' || 'vulcanisateur' =>
        const Color(0xFF37474F),
      'couture' || 'couturier' || 'brodeur' || 'cordonnier' =>
        const Color(0xFF6A1B9A),
      'construction' || 'macon' || 'plombier' || 'electricien' || 'peintre' ||
      'carreleur' =>
        const Color(0xFF1565C0),
      'bois' || 'menuisier' || 'ebeniste' => const Color(0xFF5D4037),
      'metal' || 'soudeur' || 'ferronnier' => const Color(0xFFBF360C),
      'beaute' || 'coiffeur' || 'estheticienne' => const Color(0xFFAD1457),
      'alimentation' || 'boulanger' || 'restaurateur' || 'boucher' =>
        const Color(0xFFE65100),
      'electronique' || 'reparateur' || 'frigoriste' =>
        const Color(0xFFF57F17),
      'transport' || 'taxi' || 'livreur' => const Color(0xFF283593),
      'artisanat' => const Color(0xFF6A1B9A),
      _ => const Color(0xFF455A64),
    };
  }

  static List<AppCategory> roots(List<AppCategory> all) =>
      all.where((c) => c.parentId == null).toList(growable: false);

  static List<AppCategory> leaves(List<AppCategory> all) =>
      all.where((c) => c.parentId != null).toList(growable: false);

  static AppCategory? byId(List<AppCategory> all, int id) {
    for (final c in all) {
      if (c.id == id) return c;
    }
    return null;
  }

  static AppCategory? bySlug(List<AppCategory> all, String slug) {
    for (final c in all) {
      if (c.slug == slug) return c;
    }
    return null;
  }

  static String? slugForFilter(List<AppCategory> all, String? slug) {
    if (slug == null || slug.isEmpty) return null;
    return slug;
  }
}
