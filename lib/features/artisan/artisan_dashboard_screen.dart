import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/business.dart';
import '../../state/app_state.dart';
import '../../widgets/shared_ui.dart';
import 'widgets/artisan_header.dart';
import 'widgets/business_card.dart';
import 'widgets/publish_business_helper.dart';
import 'widgets/review_card.dart';
import 'widgets/stats_row.dart';
import 'widgets/welcome_card.dart';

typedef _DashboardSnapshot = ({
  List<Business> businesses,
  List<Review> recentReviews,
  int publishedCount,
  String? userFirstName,
});

class ArtisanDashboardScreen extends StatelessWidget {
  const ArtisanDashboardScreen({
    super.key,
    this.onAddBusiness,
    this.onSeeBusinesses,
  });

  final VoidCallback? onAddBusiness;
  final VoidCallback? onSeeBusinesses;

  @override
  Widget build(BuildContext context) {
    return Selector<AppState, _DashboardSnapshot>(
      selector: (_, state) => (
        businesses: state.businesses,
        recentReviews: state.recentArtisanReviews,
        publishedCount: state.publishedCount,
        userFirstName: state.artisanProfile?.firstname ??
            state.clientProfile?.firstname,
      ),
      builder: (context, data, _) {
        final state = context.read<AppState>();
        final width = MediaQuery.sizeOf(context).width;
        final horizontalPadding = width * 0.041;
        // Réserve l'espace sous le header pour la carte flottante (évite le chevauchement serré).
        final cardReserve = width * 0.34;
        final bottomNavSpace =
            width * 0.22 + MediaQuery.paddingOf(context).bottom;

        return Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ArtisanHeader(bottomPadding: width * 0.1),
                    SizedBox(height: cardReserve),
                  ],
                ),
                Positioned(
                  left: horizontalPadding,
                  right: horizontalPadding,
                  bottom: 0,
                  child: Material(
                    color: AppColors.white,
                    elevation: 6,
                    shadowColor: Colors.black.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(16),
                    clipBehavior: Clip.antiAlias,
                    child: WelcomeCard(
                      onAddBusiness: onAddBusiness,
                      userFirstName: data.userFirstName,
                      businessCount: data.businesses.length,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: ColoredBox(
                color: AppColors.screenBg,
                child: SingleChildScrollView(
                  key: const PageStorageKey<String>('artisan_dashboard_scroll'),
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    width * 0.035,
                    horizontalPadding,
                    bottomNavSpace,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StatsRow(
                        totalBusinesses: data.businesses.length,
                        publishedCount: data.publishedCount,
                        reviewCount: state.artisanReviews.length,
                      ),
                      SizedBox(height: width * 0.045),
                      SectionHeader(
                        title: 'Mes commerces',
                        onSeeAll: onSeeBusinesses,
                      ),
                      SizedBox(height: width * 0.028),
                      ...data.businesses.map(
                        (b) => BusinessCard(
                          business: b,
                          onPublishToggle: b.id == null
                              ? null
                              : () => handleBusinessPublishToggle(
                                    context,
                                    state: state,
                                    businessId: b.id!,
                                    isDraft: b.isDraft,
                                    name: b.name,
                                  ),
                        ),
                      ),
                      SizedBox(height: width * 0.02),
                      const SectionHeader(title: 'Avis récents'),
                      SizedBox(height: width * 0.028),
                      ReviewsHorizontalList(reviews: data.recentReviews),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
