import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/shared_ui.dart';

class StatsRow extends StatelessWidget {
  const StatsRow({
    super.key,
    this.totalBusinesses = 2,
    this.publishedCount = 1,
    this.reviewCount = 24,
  });

  final int totalBusinesses;
  final int publishedCount;
  final int reviewCount;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final stats = [
      _StatItem(value: '$totalBusinesses', label: 'commerces\nau total', icon: Iconsax.shop),
      _StatItem(value: '$publishedCount', label: 'publié\nen ligne', icon: Iconsax.send_2),
      _StatItem(value: '$reviewCount', label: 'avis\nreçus', icon: Iconsax.star1),
    ];

    return Row(
      children: stats.map((stat) {
        final isLast = stat == stats.last;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: isLast ? 0 : width * 0.022),
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: width * 0.032,
                horizontal: width * 0.015,
              ),
              decoration: appCardDecoration(radius: 14),
              child: Column(
                children: [
                  Icon(
                    stat.icon,
                    color: AppColors.primaryGreen,
                    size: width * 0.058,
                  ),
                  SizedBox(height: width * 0.015),
                  Text(
                    stat.value,
                    style: TextStyle(
                      fontSize: width * 0.048,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: width * 0.006),
                  Text(
                    stat.label,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: width * 0.026,
                      color: AppColors.textSecondary,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _StatItem {
  const _StatItem({
    required this.value,
    required this.label,
    required this.icon,
  });

  final String value;
  final String label;
  final IconData icon;
}
