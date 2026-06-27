import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';

/// Bannière « Vous êtes artisan ? » — affichée dans le profil client.
class ArtisanCtaBanner extends StatelessWidget {
  const ArtisanCtaBanner({super.key, this.onAddBusiness, this.inProfile = false});

  final VoidCallback? onAddBusiness;
  final bool inProfile;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width * 0.041;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        inProfile ? 0 : horizontalPadding,
        inProfile ? 0 : 8,
        inProfile ? 0 : horizontalPadding,
        inProfile ? 0 : 24,
      ),
      child: Container(
        padding: EdgeInsets.all(width * 0.035),
        decoration: BoxDecoration(
          color: AppColors.ctaBannerBg,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _ShopIllustration(size: width * 0.13),
            SizedBox(width: width * 0.03),
            Expanded(
              child: Text(
                'Vous êtes artisan ? Enregistrez votre commerce et développez votre visibilité.',
                style: TextStyle(
                  fontSize: width * 0.031,
                  color: AppColors.textPrimary,
                  height: 1.35,
                ),
              ),
            ),
            SizedBox(width: width * 0.025),
            GestureDetector(
              onTap: onAddBusiness,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.028,
                  vertical: width * 0.028,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Ajouter mon commerce',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: width * 0.026,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopIllustration extends StatelessWidget {
  const _ShopIllustration({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: size * 0.85,
            height: size * 0.55,
            decoration: BoxDecoration(
              color: AppColors.accentYellow,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Container(
            width: size,
            height: size * 0.35,
            decoration: const BoxDecoration(
              color: AppColors.primaryGreen,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
              ),
            ),
            child: Icon(
              Iconsax.shop,
              color: AppColors.white,
              size: size * 0.24,
            ),
          ),
        ],
      ),
    );
  }
}
