import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/commerce_share_utils.dart';
import '../../../core/utils/launch_utils.dart';
import '../../../models/business.dart';
import '../../../widgets/local_image.dart';
import '../../../widgets/shared_ui.dart';
import '../../../widgets/ux_helpers.dart';

/// Carte commerce horizontale conforme à la maquette.
class BusinessCard extends StatelessWidget {
  const BusinessCard({
    super.key,
    required this.business,
    this.onPublishToggle,
    this.onEdit,
  });

  final Business business;
  final VoidCallback? onPublishToggle;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final imageSize = width * 0.21;

    return Container(
      margin: EdgeInsets.only(bottom: width * 0.028),
      decoration: appCardDecoration(radius: 14),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(width * 0.03),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LocalImage(
                    imageUrl: business.imageUrl,
                    fallbackColor: business.fallbackColor,
                    fallbackIcon: business.fallbackIcon,
                    width: imageSize,
                    height: imageSize,
                    iconSize: imageSize * 0.4,
                  ),
                ),
                SizedBox(width: width * 0.03),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              business.name,
                              style: TextStyle(
                                fontSize: width * 0.038,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          Icon(
                            Iconsax.more,
                            color: AppColors.textMuted,
                            size: width * 0.048,
                          ),
                        ],
                      ),
                      SizedBox(height: width * 0.012),
                      Text(
                        business.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: width * 0.03,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: width * 0.012),
                      Row(
                        children: [
                          Icon(
                            Iconsax.location,
                            color: AppColors.primaryGreen,
                            size: width * 0.034,
                          ),
                          SizedBox(width: width * 0.008),
                          Expanded(
                            child: Text(
                              business.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: width * 0.028,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: width * 0.012),
                      _StatusBadge(
                        label: business.status,
                        isDraft: business.isDraft,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(
            height: 1,
            color: AppColors.borderLight.withValues(alpha: 0.8),
          ),
          Padding(
            padding: EdgeInsets.symmetric(vertical: width * 0.022),
            child: Row(
              children: [
                Expanded(
                  child: _ActionItem(
                    icon: Iconsax.edit_2,
                    label: 'Modifier',
                    width: width,
                    onTap: onEdit,
                  ),
                ),
                _verticalDivider(width),
                Expanded(
                  child: _ActionItem(
                    icon: business.isDraft
                        ? Iconsax.arrow_circle_up
                        : Iconsax.minus_cirlce,
                    label: business.isDraft ? 'Publier' : 'Retirer',
                    width: width,
                    onTap: onPublishToggle,
                  ),
                ),
                _verticalDivider(width),
                Expanded(
                  child: _ActionItem(
                    icon: FontAwesomeIcons.whatsapp,
                    label: 'Partager WhatsApp',
                    width: width,
                    isBrandIcon: true,
                    onTap: () => _shareBusiness(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _shareBusiness(BuildContext context) async {
    final text = CommerceShareUtils.messageFromBusiness(business);
    final ok = await shareTextViaWhatsApp(text);
    if (!context.mounted) return;
    if (ok) {
      AppSnackBar.success(context, 'Ouverture de WhatsApp…');
    } else {
      AppSnackBar.error(context, 'WhatsApp indisponible');
    }
  }

  Widget _verticalDivider(double width) {
    return Container(
      width: 1,
      height: width * 0.08,
      color: AppColors.borderLight,
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label, required this.isDraft});

  final String label;
  final bool isDraft;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final bg = isDraft ? AppColors.draftBg : AppColors.publishedBg;
    final dot = isDraft ? AppColors.draftText : AppColors.publishedText;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.022,
        vertical: width * 0.01,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: width * 0.016,
            height: width * 0.016,
            decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
          ),
          SizedBox(width: width * 0.01),
          Text(
            label,
            style: TextStyle(
              fontSize: width * 0.026,
              fontWeight: FontWeight.w600,
              color: dot,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionItem extends StatelessWidget {
  const _ActionItem({
    required this.icon,
    required this.label,
    required this.width,
    this.isBrandIcon = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final double width;
  final bool isBrandIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isBrandIcon)
            FaIcon(icon, color: AppColors.primaryGreen, size: width * 0.038)
          else
            Icon(icon, color: AppColors.primaryGreen, size: width * 0.042),
          SizedBox(width: width * 0.012),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: width * 0.024,
                color: AppColors.textSecondary,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
