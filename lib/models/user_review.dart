class UserReview {
  const UserReview({
    this.id,
    this.serviceId,
    this.artisanId,
    required this.artisanName,
    this.serviceName = '',
    required this.category,
    required this.rating,
    required this.comment,
    required this.date,
    this.status = 'APPROVED',
  });

  final int? id;
  final int? serviceId;
  final int? artisanId;
  final String artisanName;
  final String serviceName;
  final String category;
  final double rating;
  final String comment;
  final String date;
  final String status;

  /// Colonnes SQLite (`client_reviews`).
  Map<String, Object?> toSqlMap() => {
        'id': id,
        'artisan_id': artisanId,
        'artisan_name': artisanName,
        'category': category,
        'rating': rating,
        'comment': comment,
        'date': date,
      };

  Map<String, Object?> toMap() => {
        'id': id,
        'service_id': serviceId,
        'artisan_id': artisanId,
        'artisan_name': artisanName,
        'service_name': serviceName,
        'category': category,
        'rating': rating,
        'comment': comment,
        'date': date,
        'status': status,
      };

  factory UserReview.fromMap(Map<String, Object?> map) => UserReview(
        id: map['id'] as int?,
        serviceId: map['service_id'] as int?,
        artisanId: map['artisan_id'] as int?,
        artisanName: map['artisan_name'] as String,
        serviceName: map['service_name'] as String? ?? '',
        category: map['category'] as String,
        rating: (map['rating'] as num).toDouble(),
        comment: map['comment'] as String,
        date: map['date'] as String,
        status: map['status'] as String? ?? 'APPROVED',
      );
}
