import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';

class AppNavIcon extends StatelessWidget {
  const AppNavIcon({
    super.key,
    required this.icon,
    required this.isActive,
    required this.iconSize,
    required this.activeBg,
  });

  final IconData icon;
  final bool isActive;
  final double iconSize;
  final double activeBg;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: isActive ? activeBg : activeBg * 0.75,
      height: isActive ? activeBg * 0.72 : activeBg * 0.6,
      decoration: BoxDecoration(
        color: isActive ? AppColors.lightGreen : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Icon(
        icon,
        color: isActive ? AppColors.primaryGreen : AppColors.textMuted,
        size: iconSize,
      ),
    );
  }
}

/// Icônes stables — évite user5 qui disparaît à l'activation.
class NavIcons {
  static const home = Iconsax.home;
  static const voice = Iconsax.microphone_2;
  static const favorites = Iconsax.heart;
  static const reviews = Iconsax.message;
  static const profile = Iconsax.profile_circle;
  static const shop = Iconsax.shop;
  static const star = Iconsax.star;
}
