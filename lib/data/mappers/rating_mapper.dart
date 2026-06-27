import '../../models/user_review.dart';
import '../../models/business.dart';
import 'metier_mapper.dart';

abstract final class RatingMapper {
  RatingMapper._();

  static UserReview clientRatingFromJson(
    Map<String, dynamic> json, {
    int? metierId,
    String? metierName,
    String? category,
  }) {
    return UserReview(
      id: (json['id'] as num?)?.toInt(),
      serviceId: (json['serviceId'] as num?)?.toInt(),
      artisanId: metierId ?? (json['metierId'] as num?)?.toInt(),
      artisanName: metierName ??
          json['metierName'] as String? ??
          json['serviceName'] as String? ??
          'Commerce',
      serviceName: json['serviceName'] as String? ?? '',
      category: category ?? '',
      rating: (json['starRating'] as num?)?.toDouble() ??
          (json['rating'] as num?)?.toDouble() ??
          0,
      comment: json['comment'] as String? ?? '',
      date: MetierMapper.formatInstant(json['createdAt']),
      status: json['status'] as String? ?? 'APPROVED',
    );
  }

  static Review artisanReviewFromJson(Map<String, dynamic> json) {
    return Review(
      id: (json['id'] as num?)?.toInt(),
      userName: json['clientName'] as String? ?? 'Client',
      timeAgo: MetierMapper.formatInstant(json['createdAt']),
      businessName: json['metierName'] as String? ??
          json['serviceName'] as String? ??
          '',
      rating: (json['starRating'] as num?)?.toDouble() ?? 0,
      comment: json['comment'] as String? ?? '',
      avatarUrl: '',
    );
  }

  static List<Review> publicReviewsFromPage(dynamic pageJson) {
    final content = MetierMapper.pageContent(pageJson);
    return content.map(artisanReviewFromJson).toList();
  }
}
