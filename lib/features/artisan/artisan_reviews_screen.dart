import 'package:flutter/material.dart';

import 'package:iconsax/iconsax.dart';

import 'package:provider/provider.dart';



import '../../core/theme/app_colors.dart';

import '../../models/business.dart';

import '../../state/app_state.dart';

import '../../widgets/shared_ui.dart';

import '../../widgets/ux_helpers.dart';

import 'widgets/artisan_sub_page_layout.dart';



typedef _ReviewsSnapshot = ({

  List<Review> reviews,

  double averageRating,

});



class ArtisanReviewsScreen extends StatelessWidget {

  const ArtisanReviewsScreen({super.key});



  @override

  Widget build(BuildContext context) {

    final width = MediaQuery.sizeOf(context).width;



    return Selector<AppState, _ReviewsSnapshot>(

      selector: (_, state) => (

        reviews: state.artisanReviews,

        averageRating: state.averageArtisanRating,

      ),

      builder: (context, data, _) {

        final reviews = data.reviews;

        final avg = data.averageRating;



        return ArtisanSubPageLayout(

          title: 'Avis',

          subtitle: '${reviews.length} avis reçus',

          onRefresh: () => context.read<AppState>().refreshArtisanReviews(),

          headerBottom: Container(
            padding: EdgeInsets.all(width * 0.035),
            decoration: const BoxDecoration(
              color: AppColors.white,
            ),
            child: Row(

              children: [

                Column(

                  children: [

                    Text(

                      avg.toStringAsFixed(1),

                      style: TextStyle(

                        fontSize: width * 0.08,

                        fontWeight: FontWeight.w800,

                        color: AppColors.primaryGreen,

                        height: 1,

                      ),

                    ),

                    SizedBox(height: width * 0.01),

                    Row(

                      children: List.generate(

                        5,

                        (i) => Icon(

                          Iconsax.star1,

                          color: i < avg.round()

                              ? AppColors.starYellow

                              : AppColors.borderLight,

                          size: width * 0.032,

                        ),

                      ),

                    ),

                  ],

                ),

                SizedBox(width: width * 0.05),

                Expanded(

                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [

                      Text(

                        'Note moyenne',

                        style: TextStyle(

                          fontSize: width * 0.034,

                          fontWeight: FontWeight.w700,

                          color: AppColors.textPrimary,

                        ),

                      ),

                      SizedBox(height: width * 0.008),

                      Text(

                        'Basée sur ${reviews.length} avis clients',

                        style: TextStyle(

                          fontSize: width * 0.029,

                          color: AppColors.textSecondary,

                        ),

                      ),

                    ],

                  ),

                ),

              ],

            ),

          ),

          child: reviews.isEmpty

              ? const AppEmptyState(

                  icon: Iconsax.star,

                  title: 'Aucun avis pour le moment',

                  subtitle:

                      'Vos clients pourront laisser un avis sur vos commerces.',

                )

              : Column(

                  children:

                      reviews.map((r) => _ReviewListCard(review: r)).toList(),

                ),

        );

      },

    );

  }

}



class _ReviewListCard extends StatelessWidget {

  const _ReviewListCard({required this.review});



  final Review review;



  @override

  Widget build(BuildContext context) {

    final width = MediaQuery.sizeOf(context).width;



    return Container(

      margin: EdgeInsets.only(bottom: width * 0.03),

      padding: EdgeInsets.all(width * 0.04),

      decoration: appCardDecoration(radius: 14),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Row(

            children: [

              CircleAvatar(

                radius: width * 0.048,

                backgroundColor: review.avatarColor,

                child: Text(

                  review.userName[0],

                  style: const TextStyle(

                    color: AppColors.white,

                    fontWeight: FontWeight.w700,

                  ),

                ),

              ),

              SizedBox(width: width * 0.03),

              Expanded(

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Text(

                      review.userName,

                      style: TextStyle(

                        fontSize: width * 0.036,

                        fontWeight: FontWeight.w700,

                        color: AppColors.textPrimary,

                      ),

                    ),

                    Text(

                      review.timeAgo,

                      style: TextStyle(

                        fontSize: width * 0.027,

                        color: AppColors.textMuted,

                      ),

                    ),

                  ],

                ),

              ),

              Row(

                children: [

                  Icon(

                    Iconsax.star1,

                    color: AppColors.starYellow,

                    size: width * 0.034,

                  ),

                  SizedBox(width: width * 0.008),

                  Text(

                    '${review.rating}',

                    style: TextStyle(

                      fontSize: width * 0.034,

                      fontWeight: FontWeight.w700,

                      color: AppColors.textPrimary,

                    ),

                  ),

                ],

              ),

            ],

          ),

          SizedBox(height: width * 0.018),

          Container(

            padding: EdgeInsets.symmetric(

              horizontal: width * 0.022,

              vertical: width * 0.008,

            ),

            decoration: BoxDecoration(

              color: AppColors.lightGreenBg,

              borderRadius: BorderRadius.circular(8),

            ),

            child: Text(

              review.businessName,

              style: TextStyle(

                fontSize: width * 0.028,

                fontWeight: FontWeight.w600,

                color: AppColors.primaryGreen,

              ),

            ),

          ),

          SizedBox(height: width * 0.018),

          Text(

            '"${review.comment}"',

            style: TextStyle(

              fontSize: width * 0.032,

              color: AppColors.textSecondary,

              height: 1.4,

              fontStyle: FontStyle.italic,

            ),

          ),

        ],

      ),

    );

  }

}


