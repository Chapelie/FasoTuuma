import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

/// Catégories disponibles pour les commerces (hors « Tous »).
class BusinessCategories {
  BusinessCategories._();

  static const labels = [
    'Mécanicien',
    'Couturier',
    'Coiffeur',
    'Soudeur',
    'Électricien',
    'Plombier',
  ];

  static IconData iconFor(String category) {
    switch (category) {
      case 'Mécanicien':
        return Iconsax.setting_2;
      case 'Couturier':
        return Iconsax.scissor;
      case 'Coiffeur':
        return Iconsax.scissor5;
      case 'Soudeur':
        return Iconsax.mask;
      case 'Électricien':
        return Iconsax.flash_1;
      case 'Plombier':
        return Iconsax.drop;
      default:
        return Iconsax.shop;
    }
  }

  static Color colorFor(String category) {
    switch (category) {
      case 'Mécanicien':
        return const Color(0xFF37474F);
      case 'Couturier':
        return const Color(0xFF6A1B9A);
      case 'Coiffeur':
        return const Color(0xFFAD1457);
      case 'Soudeur':
        return const Color(0xFFBF360C);
      case 'Électricien':
        return const Color(0xFFF57F17);
      case 'Plombier':
        return const Color(0xFF1565C0);
      default:
        return const Color(0xFF455A64);
    }
  }

  static String? labelForSlug(String slug) {
    const slugToLabel = {
      'mecanicien-auto': 'Mécanicien',
      'mecanicien-moto': 'Mécanicien',
      'vulcanisateur': 'Mécanicien',
      'couturier': 'Couturier',
      'brodeur': 'Couturier',
      'cordonnier': 'Couturier',
      'coiffeur': 'Coiffeur',
      'estheticienne': 'Coiffeur',
      'soudeur': 'Soudeur',
      'ferronnier': 'Soudeur',
      'electricien-batiment': 'Électricien',
      'reparateur-telephone': 'Électricien',
      'frigoriste': 'Électricien',
      'plombier': 'Plombier',
      'macon': 'Plombier',
      'peintre-batiment': 'Plombier',
      'carreleur': 'Plombier',
    };
    return slugToLabel[slug];
  }
}
