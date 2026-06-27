import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../state/app_state.dart';
import '../../widgets/shared_ui.dart';
import 'widgets/artisan_sub_page_layout.dart';

typedef _StatsSnapshot = ({
  double averageRating,
  int reviewCount,
  int publishedCount,
  int draftCount,
  int favoriteCount,
  int businessCount,
});

class ArtisanStatsScreen extends StatelessWidget {
  const ArtisanStatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Selector<AppState, _StatsSnapshot>(
      selector: (_, state) => (
        averageRating: state.averageArtisanRating,
        reviewCount: state.artisanReviews.length,
        publishedCount: state.publishedCount,
        draftCount: state.draftCount,
        favoriteCount: state.favoriteArtisans.length,
        businessCount: state.businesses.length,
      ),
      builder: (context, data, _) {
        final stats = [
          _StatItem(
            icon: Iconsax.star1,
            label: 'Note moyenne',
            value: data.averageRating.toStringAsFixed(1),
            color: AppColors.accentYellow,
          ),
          _StatItem(
            icon: Iconsax.message_text,
            label: 'Avis reçus',
            value: '${data.reviewCount}',
            color: AppColors.primaryGreen,
          ),
          _StatItem(
            icon: Iconsax.shop,
            label: 'Commerces publiés',
            value: '${data.publishedCount}',
            color: AppColors.primaryGreen,
          ),
          _StatItem(
            icon: Iconsax.document,
            label: 'Brouillons',
            value: '${data.draftCount}',
            color: AppColors.textSecondary,
          ),
          _StatItem(
            icon: Iconsax.heart,
            label: 'Favoris clients',
            value: '${data.favoriteCount}',
            color: Colors.red.shade400,
          ),
          _StatItem(
            icon: Iconsax.chart_2,
            label: 'Total commerces',
            value: '${data.businessCount}',
            color: AppColors.primaryGreen,
          ),
        ];

        return ArtisanPushedPageLayout(
          title: 'Mes statistiques',
          subtitle: 'Vue d\'ensemble de votre activité',
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: width * 0.03,
              mainAxisSpacing: width * 0.03,
              childAspectRatio: 1.05,
            ),
            itemCount: stats.length,
            itemBuilder: (context, index) {
              final stat = stats[index];
              return Container(
                padding: EdgeInsets.all(width * 0.04),
                decoration: appCardDecoration(radius: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(stat.icon, color: stat.color, size: width * 0.08),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stat.value,
                          style: TextStyle(
                            fontSize: width * 0.07,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            height: 1,
                          ),
                        ),
                        SizedBox(height: width * 0.01),
                        Text(
                          stat.label,
                          style: TextStyle(
                            fontSize: width * 0.028,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _StatItem {
  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
}
