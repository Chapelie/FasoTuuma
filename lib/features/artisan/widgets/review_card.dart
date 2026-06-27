import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/business.dart';
import '../../../widgets/local_image.dart';
import '../../../widgets/shared_ui.dart';
import '../../../widgets/ux_helpers.dart';

class ReviewCard extends StatelessWidget {
  const ReviewCard({super.key, required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Container(
      width: width * 0.72,
      margin: EdgeInsets.only(right: width * 0.03),
      padding: EdgeInsets.all(width * 0.035),
      decoration: appCardDecoration(radius: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              LocalAvatar(
                imageUrl: review.avatarUrl,
                radius: width * 0.042,
                fallbackColor: review.avatarColor,
                fallbackIcon: Icons.person,
                iconColor: AppColors.white,
              ),
              SizedBox(width: width * 0.02),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.userName,
                      style: TextStyle(
                        fontSize: width * 0.034,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      review.timeAgo,
                      style: TextStyle(
                        fontSize: width * 0.026,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: width * 0.02),
          Text(
            review.businessName,
            style: TextStyle(
              fontSize: width * 0.028,
              color: AppColors.primaryGreen,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: width * 0.012),
          StarRatingRow(rating: review.rating, size: width * 0.03),
          SizedBox(height: width * 0.018),
          Text(
            '"${review.comment}"',
            style: TextStyle(
              fontSize: width * 0.029,
              color: AppColors.textSecondary,
              height: 1.4,
              fontStyle: FontStyle.italic,
            ),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class ReviewsHorizontalList extends StatelessWidget {
  const ReviewsHorizontalList({super.key, required this.reviews});

  final List<Review> reviews;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SizedBox(
      height: width * 0.42,
      child: reviews.isEmpty
          ? Center(
              child: Text(
                'Aucun avis récent',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: width * 0.032,
                ),
              ),
            )
          : ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.zero,
              itemCount: reviews.length,
              itemBuilder: (context, index) =>
                  ReviewCard(review: reviews[index]),
            ),
    );
  }
}
