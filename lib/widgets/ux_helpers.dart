import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';

import '../core/theme/app_colors.dart';
import 'header_pattern_background.dart';
import 'shared_ui.dart';

/// Retour haptique léger pour les interactions courantes.
class AppHaptics {
  static void light() => HapticFeedback.lightImpact();
  static void selection() => HapticFeedback.selectionClick();
}

/// Snackbar thématisée cohérente avec l'app.
class AppSnackBar {
  static void show(
    BuildContext context, {
    required String message,
    IconData? icon,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: backgroundColor ?? AppColors.textPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
          duration: duration,
          content: Row(
            children: [
              if (icon != null) ...[
                Icon(icon, color: AppColors.white, size: 20),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }

  static void success(BuildContext context, String message) =>
      show(context, message: message, icon: Iconsax.tick_circle);

  static void error(BuildContext context, String message) =>
      show(
        context,
        message: message,
        icon: Iconsax.warning_2,
        backgroundColor: Colors.red.shade700,
      );

  static void info(BuildContext context, String message) =>
      show(
        context,
        message: message,
        icon: Iconsax.info_circle,
        backgroundColor: AppColors.primaryGreen,
      );
}

/// État vide réutilisable avec icône, titre et CTA optionnel.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.06,
        vertical: width * 0.1,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: width * 0.22,
            height: width * 0.22,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppColors.primaryGreen,
              size: width * 0.1,
            ),
          ),
          SizedBox(height: width * 0.045),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: width * 0.04,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          if (subtitle != null) ...[
            SizedBox(height: width * 0.02),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: width * 0.033,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: width * 0.05),
            FilledButton(
              onPressed: () {
                AppHaptics.light();
                onAction!();
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.08,
                  vertical: width * 0.032,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                actionLabel!,
                style: TextStyle(
                  fontSize: width * 0.034,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bottom sheet pour les fonctionnalités en cours de développement.
Future<void> showComingSoonSheet(
  BuildContext context, {
  required String title,
  String? description,
}) {
  AppHaptics.light();
  final width = MediaQuery.sizeOf(context).width;

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(width * 0.06)),
    ),
    builder: (context) => Padding(
      padding: EdgeInsets.fromLTRB(
        width * 0.06,
        width * 0.04,
        width * 0.06,
        width * 0.06 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: width * 0.12,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.borderLight,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: width * 0.05),
          const AppLogo(size: 56),
          SizedBox(height: width * 0.04),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: width * 0.045,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: width * 0.025),
          Text(
            description ??
                'Cette fonctionnalité sera disponible dans une prochaine mise à jour.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: width * 0.034,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          SizedBox(height: width * 0.05),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => Navigator.pop(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(vertical: width * 0.035),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Compris'),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Ligne d'étoiles cohérente dans toute l'app.
class StarRatingRow extends StatelessWidget {
  const StarRatingRow({
    super.key,
    required this.rating,
    this.size,
    this.showValue = true,
  });

  final double rating;
  final double? size;
  final bool showValue;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final starSize = size ?? width * 0.034;
    final filled = rating.round().clamp(0, 5);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...List.generate(
          5,
          (i) => Icon(
            Iconsax.star1,
            color: i < filled ? AppColors.starYellow : AppColors.borderLight,
            size: starSize,
          ),
        ),
        if (showValue) ...[
          SizedBox(width: starSize * 0.4),
          Text(
            rating.toStringAsFixed(rating == rating.roundToDouble() ? 0 : 1),
            style: TextStyle(
              fontSize: starSize * 0.95,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ],
    );
  }
}

/// Écran de chargement initial avec branding.
class AppLoadingScreen extends StatelessWidget {
  const AppLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: HeaderPatternBackground(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppLogo(size: 120),
              SizedBox(height: width * 0.05),
              const AppTitleText(fontSize: 28),
              SizedBox(height: width * 0.015),
              Text(
                'Artisans près de vous',
                style: TextStyle(
                  fontSize: width * 0.035,
                  color: AppColors.white.withValues(alpha: 0.85),
                ),
              ),
              SizedBox(height: width * 0.08),
              SizedBox(
                width: width * 0.08,
                height: width * 0.08,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.accentYellow,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirmer',
  String cancelLabel = 'Annuler',
  bool isDestructive = false,
}) async {
  AppHaptics.light();
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          style: FilledButton.styleFrom(
            backgroundColor:
                isDestructive ? Colors.red.shade600 : AppColors.primaryGreen,
          ),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
