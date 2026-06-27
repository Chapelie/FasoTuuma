import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/launch_utils.dart';
import '../../../models/artisan.dart';
import '../../../widgets/local_image.dart';
import '../../../widgets/shared_ui.dart';
import '../../../widgets/ux_helpers.dart';

class ArtisanCard extends StatelessWidget {
  const ArtisanCard({
    super.key,
    required this.artisan,
    this.distanceLabel,
    this.isFavorite = false,
    this.onTap,
    this.onFavoriteToggle,
    this.onLocationTap,
  });

  final Artisan artisan;
  final String? distanceLabel;
  final bool isFavorite;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteToggle;
  final VoidCallback? onLocationTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final imageSize = width * 0.2;
    final actionSize = (width * 0.115).clamp(48.0, 56.0);

    return Material(
      color: AppColors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          margin: EdgeInsets.only(bottom: width * 0.03),
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.03,
            vertical: width * 0.032,
          ),
          decoration: appCardDecoration(radius: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                _ArtisanThumbnail(size: imageSize, artisan: artisan),
                SizedBox(width: width * 0.03),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              artisan.name,
                              style: TextStyle(
                                fontSize: width * 0.038,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (onFavoriteToggle != null)
                            IconButton(
                              onPressed: () {
                                AppHaptics.selection();
                                onFavoriteToggle!();
                              },
                              icon: Icon(
                                isFavorite ? Iconsax.heart5 : Iconsax.heart,
                                color: isFavorite
                                    ? AppColors.primaryGreen
                                    : AppColors.textMuted,
                              ),
                              iconSize: width * 0.048,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              padding: EdgeInsets.zero,
                            ),
                        ],
                      ),
                      SizedBox(height: width * 0.006),
                      Text(
                        artisan.category,
                        style: TextStyle(
                          fontSize: width * 0.031,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: width * 0.012),
                      StarRatingRow(
                        rating: artisan.rating,
                        size: width * 0.032,
                      ),
                      SizedBox(height: width * 0.004),
                      Text(
                        '(${artisan.reviewCount} avis)',
                        style: TextStyle(
                          fontSize: width * 0.028,
                          color: AppColors.textMuted,
                        ),
                      ),
                      SizedBox(height: width * 0.012),
                      GestureDetector(
                        onTap: onLocationTap,
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          children: [
                            Icon(
                              Iconsax.location,
                              color: AppColors.primaryGreen,
                              size: width * 0.034,
                            ),
                            SizedBox(width: width * 0.008),
                            Flexible(
                              child: Text(
                                '${distanceLabel ?? artisan.distance} • ${artisan.location}',
                                style: TextStyle(
                                  fontSize: width * 0.028,
                                  color: onLocationTap != null
                                      ? AppColors.primaryGreen
                                      : AppColors.textSecondary,
                                  fontWeight: onLocationTap != null
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (onLocationTap != null) ...[
                              SizedBox(width: width * 0.008),
                              Icon(
                                Iconsax.map,
                                color: AppColors.primaryGreen,
                                size: width * 0.032,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: width * 0.02),
                SizedBox(
                  width: actionSize,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _ActionButton(
                        size: actionSize,
                        backgroundColor: AppColors.phoneButtonBg,
                        icon: Iconsax.call,
                        iconColor: AppColors.primaryGreen,
                        onTap: () => _launchCall(context),
                      ),
                      _ActionButton(
                        size: actionSize,
                        backgroundColor: AppColors.primaryGreen,
                        onTap: () => _launchWhatsApp(context),
                        child: FaIcon(
                          FontAwesomeIcons.whatsapp,
                          color: AppColors.white,
                          size: actionSize * 0.44,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ),
      ),
    );
  }

  Future<void> _launchCall(BuildContext context) async {
    AppHaptics.light();
    final ok = await launchPhoneCall(artisan.phone);
    if (!context.mounted) return;
    if (!ok) {
      AppSnackBar.error(context, 'Impossible d\'ouvrir l\'appel téléphonique');
    }
  }

  Future<void> _launchWhatsApp(BuildContext context) async {
    AppHaptics.light();
    final ok = await launchWhatsApp(artisan.phone);
    if (!context.mounted) return;
    if (!ok) {
      AppSnackBar.error(context, 'WhatsApp n\'est pas disponible sur cet appareil');
    }
  }
}

class _ArtisanThumbnail extends StatelessWidget {
  const _ArtisanThumbnail({required this.size, required this.artisan});

  final double size;
  final Artisan artisan;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheSize = (size * dpr).round();

    return LocalImage(
      imageUrl: artisan.imageUrl,
      fallbackColor: artisan.fallbackColor,
      fallbackIcon: artisan.fallbackIcon,
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(12),
      memCacheWidth: cacheSize,
      memCacheHeight: cacheSize,
      iconSize: size * 0.4,
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.size,
    required this.backgroundColor,
    this.icon,
    this.iconColor,
    this.child,
    this.onTap,
  });

  final double size;
  final Color backgroundColor;
  final IconData? icon;
  final Color? iconColor;
  final Widget? child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: backgroundColor,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: size,
          height: size,
          child: Center(
            child: child ?? Icon(icon, color: iconColor, size: size * 0.44),
          ),
        ),
      ),
    );
  }
}
