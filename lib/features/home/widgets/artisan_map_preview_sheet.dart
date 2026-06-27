import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/launch_utils.dart';
import '../../../models/artisan.dart';
import '../../../widgets/local_image.dart';
import '../../../widgets/ux_helpers.dart';

class ArtisanMapPreviewSheet extends StatelessWidget {
  const ArtisanMapPreviewSheet({
    super.key,
    required this.artisan,
    required this.distanceLabel,
    required this.onDetail,
    this.onClose,
  });

  final Artisan artisan;
  final String distanceLabel;
  final VoidCallback onDetail;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final imageSize = width * 0.18;

    return Material(
      color: AppColors.white,
      elevation: 12,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            width * 0.041,
            10,
            width * 0.041,
            width * 0.02,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: width * 0.028),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: LocalImage(
                      imageUrl: artisan.imageUrl,
                      fallbackColor: artisan.fallbackColor,
                      fallbackIcon: artisan.fallbackIcon,
                      width: imageSize,
                      height: imageSize,
                      iconSize: imageSize * 0.4,
                    ),
                  ),
                  SizedBox(width: width * 0.032),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          artisan.name,
                          style: TextStyle(
                            fontSize: width * 0.04,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: width * 0.008),
                        Text(
                          artisan.category,
                          style: TextStyle(
                            fontSize: width * 0.031,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: width * 0.012),
                        Row(
                          children: [
                            Icon(
                              Iconsax.star1,
                              color: AppColors.starYellow,
                              size: width * 0.038,
                            ),
                            SizedBox(width: width * 0.01),
                            Text(
                              '${artisan.rating} (${artisan.reviewCount})',
                              style: TextStyle(
                                fontSize: width * 0.03,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            SizedBox(width: width * 0.025),
                            Icon(
                              Iconsax.location,
                              color: AppColors.primaryGreen,
                              size: width * 0.034,
                            ),
                            SizedBox(width: width * 0.008),
                            Flexible(
                              child: Text(
                                distanceLabel,
                                style: TextStyle(
                                  fontSize: width * 0.03,
                                  color: AppColors.textSecondary,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (onClose != null)
                    IconButton(
                      onPressed: onClose,
                      icon: const Icon(Iconsax.close_circle),
                      color: AppColors.textMuted,
                      iconSize: width * 0.055,
                      constraints: const BoxConstraints(
                        minWidth: 40,
                        minHeight: 40,
                      ),
                    ),
                ],
              ),
              SizedBox(height: width * 0.028),
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: () {
                        AppHaptics.light();
                        onDetail();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        foregroundColor: AppColors.white,
                        padding: EdgeInsets.symmetric(vertical: width * 0.028),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      icon: Icon(Iconsax.eye, size: width * 0.042),
                      label: Text(
                        'Voir la fiche',
                        style: TextStyle(
                          fontSize: width * 0.032,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.025),
                  _ActionButton(
                    icon: Iconsax.call,
                    onTap: () => _call(context),
                  ),
                  SizedBox(width: width * 0.02),
                  _ActionButton(
                    icon: FontAwesomeIcons.whatsapp,
                    isBrand: true,
                    onTap: () => _whatsapp(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _call(BuildContext context) async {
    AppHaptics.light();
    final ok = await launchPhoneCall(artisan.phone);
    if (!context.mounted) return;
    if (!ok) AppSnackBar.error(context, 'Impossible d\'appeler ce numéro');
  }

  Future<void> _whatsapp(BuildContext context) async {
    AppHaptics.light();
    final ok = await launchWhatsApp(artisan.phone);
    if (!context.mounted) return;
    if (!ok) AppSnackBar.error(context, 'WhatsApp indisponible');
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.onTap,
    this.isBrand = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final bool isBrand;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final size = (width * 0.115).clamp(48.0, 56.0);

    return Material(
      color: AppColors.phoneButtonBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: isBrand ? const Color(0xFF25D366) : AppColors.primaryGreen,
            size: width * 0.048,
          ),
        ),
      ),
    );
  }
}

class MapArtisanCarousel extends StatelessWidget {
  const MapArtisanCarousel({
    super.key,
    required this.artisans,
    required this.selectedId,
    required this.distanceLabelFor,
    required this.onArtisanTap,
  });

  final List<Artisan> artisans;
  final int? selectedId;
  final String Function(Artisan) distanceLabelFor;
  final ValueChanged<Artisan> onArtisanTap;

  @override
  Widget build(BuildContext context) {
    if (artisans.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;

    return SizedBox(
      height: width * 0.19,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: width * 0.041),
        itemCount: artisans.length,
        separatorBuilder: (_, _) => SizedBox(width: width * 0.025),
        itemBuilder: (context, index) {
          final artisan = artisans[index];
          final selected = artisan.id == selectedId;

          return _CarouselChip(
            artisan: artisan,
            selected: selected,
            distanceLabel: distanceLabelFor(artisan),
            onTap: () => onArtisanTap(artisan),
          );
        },
      ),
    );
  }
}

class _CarouselChip extends StatelessWidget {
  const _CarouselChip({
    required this.artisan,
    required this.selected,
    required this.distanceLabel,
    required this.onTap,
  });

  final Artisan artisan;
  final bool selected;
  final String distanceLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Material(
      color: selected ? AppColors.primaryGreen : AppColors.white,
      elevation: selected ? 4 : 2,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: width * 0.44,
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.028,
            vertical: width * 0.022,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: selected
                ? null
                : Border.all(color: AppColors.borderLight),
          ),
          child: Row(
            children: [
              Container(
                width: width * 0.09,
                height: width * 0.09,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.white.withValues(alpha: 0.2)
                      : artisan.fallbackColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  artisan.fallbackIcon,
                  color: selected ? AppColors.white : artisan.fallbackColor,
                  size: width * 0.045,
                ),
              ),
              SizedBox(width: width * 0.022),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      artisan.name,
                      style: TextStyle(
                        fontSize: width * 0.031,
                        fontWeight: FontWeight.w700,
                        color: selected
                            ? AppColors.white
                            : AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      distanceLabel,
                      style: TextStyle(
                        fontSize: width * 0.027,
                        color: selected
                            ? AppColors.white.withValues(alpha: 0.85)
                            : AppColors.textSecondary,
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
}
