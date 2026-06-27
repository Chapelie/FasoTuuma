import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import 'header_pattern_background.dart';

/// Ombre légère des cartes, conforme aux maquettes.
BoxDecoration appCardDecoration({double radius = 16}) {
  return BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.06),
        blurRadius: 10,
        offset: const Offset(0, 2),
      ),
    ],
  );
}

/// Barre de recherche du header — détachée du fond vert par une ombre.
BoxDecoration headerSearchBarDecoration({required double radius}) {
  return BoxDecoration(
    color: AppColors.white,
    borderRadius: BorderRadius.circular(radius),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withValues(alpha: 0.12),
        blurRadius: 14,
        offset: const Offset(0, 4),
      ),
    ],
  );
}

/// En-tête de section avec lien « Voir tout > ».
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.onSeeAll,
  });

  final String title;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: width * 0.042,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Voir tout',
                  style: TextStyle(
                    fontSize: width * 0.034,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryGreen,
                  ),
                ),
                Icon(
                  Icons.chevron_right,
                  color: AppColors.primaryGreen,
                  size: width * 0.05,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Logo Faso Tuuma réutilisable.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    required this.size,
    this.zoom = 2.6,
  });

  final double size;

  /// Compense la marge transparente autour du pin dans logo.png.
  final double zoom;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: ClipRect(
        child: Transform.scale(
          scale: zoom,
          child: Image.asset(
            AppAssets.logo,
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}

/// Sélection interactive de note (1 à 5 étoiles).
class InteractiveStarRating extends StatelessWidget {
  const InteractiveStarRating({
    super.key,
    required this.rating,
    required this.onChanged,
    this.size,
  });

  final int rating;
  final ValueChanged<int> onChanged;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final starSize = size ?? width * 0.09;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final star = index + 1;
        final filled = star <= rating;
        return IconButton(
          onPressed: () => onChanged(star),
          icon: Icon(
            Icons.star_rounded,
            color: filled ? AppColors.starYellow : AppColors.borderLight,
            size: starSize,
          ),
        );
      }),
    );
  }
}

/// Titre Faso Tuuma avec couleurs de la marque.
class AppTitleText extends StatelessWidget {
  const AppTitleText({super.key, required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
        children: const [
          TextSpan(text: 'Faso ', style: TextStyle(color: AppColors.white)),
          TextSpan(text: 'Tuuma', style: TextStyle(color: AppColors.accentYellow)),
        ],
      ),
    );
  }
}
