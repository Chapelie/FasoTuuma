import 'package:flutter/material.dart';

import 'package:iconsax/iconsax.dart';

import 'package:provider/provider.dart';



import '../../core/theme/app_colors.dart';

import '../../models/user_review.dart';

import '../../state/app_state.dart';

import '../../widgets/shared_ui.dart';

import '../../widgets/ux_helpers.dart';

import '../client/widgets/client_page_header.dart';



class MyReviewsScreen extends StatelessWidget {

  const MyReviewsScreen({super.key});



  @override

  Widget build(BuildContext context) {

    return Selector<AppState, List<UserReview>>(

      selector: (_, state) => state.clientReviews,

      builder: (context, reviews, _) {

        return ClientSubPageLayout(

          title: 'Mes avis',

          subtitle: '${reviews.length} avis publiés',

          onRefresh: () => context.read<AppState>().refreshClientReviews(),

          child: reviews.isEmpty

              ? const AppEmptyState(

                  icon: Iconsax.star,

                  title: 'Aucun avis publié',

                  subtitle:

                      'Après une visite, partagez votre expérience sur le commerce.',

                )

              : Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: reviews

                      .map((review) => _MyReviewCard(review: review))

                      .toList(),

                ),

        );

      },

    );

  }

}



class _MyReviewCard extends StatelessWidget {

  const _MyReviewCard({required this.review});



  final UserReview review;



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

              Container(

                width: width * 0.11,

                height: width * 0.11,

                decoration: BoxDecoration(

                  color: AppColors.lightGreen,

                  borderRadius: BorderRadius.circular(10),

                ),

                child: Icon(

                  Iconsax.shop,

                  color: AppColors.primaryGreen,

                  size: width * 0.055,

                ),

              ),

              SizedBox(width: width * 0.03),

              Expanded(

                child: Column(

                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [

                    Text(

                      review.artisanName,

                      style: TextStyle(

                        fontSize: width * 0.038,

                        fontWeight: FontWeight.w700,

                        color: AppColors.textPrimary,

                      ),

                    ),

                    Text(
                      review.category.isNotEmpty
                          ? review.category
                          : 'Commerce',
                      style: TextStyle(

                        fontSize: width * 0.03,

                        color: AppColors.textSecondary,

                      ),

                    ),

                  ],

                ),

              ),

              Text(

                review.date,

                style: TextStyle(

                  fontSize: width * 0.026,

                  color: AppColors.textMuted,

                ),

              ),

            ],

          ),

          SizedBox(height: width * 0.02),

          StarRatingRow(rating: review.rating, size: width * 0.038),
          if (review.status != 'APPROVED') ...[
            SizedBox(height: width * 0.012),
            Text(
              review.status == 'PENDING'
                  ? 'En cours de validation'
                  : 'Non publié',
              style: TextStyle(
                fontSize: width * 0.028,
                color: AppColors.textMuted,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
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


