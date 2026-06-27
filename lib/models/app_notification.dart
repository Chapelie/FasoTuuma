enum NotificationType {
  review,
  promotion,
  artisanNearby,
  message,
  system;

  static NotificationType fromString(String value) {
    switch (value) {
      case 'review':
        return NotificationType.review;
      case 'promotion':
        return NotificationType.promotion;
      case 'artisan_nearby':
        return NotificationType.artisanNearby;
      case 'message':
        return NotificationType.message;
      default:
        return NotificationType.system;
    }
  }

  String get storageValue {
    switch (this) {
      case NotificationType.review:
        return 'review';
      case NotificationType.promotion:
        return 'promotion';
      case NotificationType.artisanNearby:
        return 'artisan_nearby';
      case NotificationType.message:
        return 'message';
      case NotificationType.system:
        return 'system';
    }
  }
}

class AppNotification {
  const AppNotification({
    this.id,
    required this.title,
    required this.body,
    required this.type,
    this.isRead = false,
    required this.createdAt,
    this.artisanId,
  });

  final int? id;
  final String title;
  final String body;
  final NotificationType type;
  final bool isRead;
  final String createdAt;
  final int? artisanId;

  AppNotification copyWith({
    int? id,
    String? title,
    String? body,
    NotificationType? type,
    bool? isRead,
    String? createdAt,
    int? artisanId,
  }) =>
      AppNotification(
        id: id ?? this.id,
        title: title ?? this.title,
        body: body ?? this.body,
        type: type ?? this.type,
        isRead: isRead ?? this.isRead,
        createdAt: createdAt ?? this.createdAt,
        artisanId: artisanId ?? this.artisanId,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type.storageValue,
        'is_read': isRead ? 1 : 0,
        'created_at': createdAt,
        'artisan_id': artisanId,
      };

  factory AppNotification.fromMap(Map<String, Object?> map) => AppNotification(
        id: map['id'] as int?,
        title: map['title'] as String,
        body: map['body'] as String,
        type: NotificationType.fromString(map['type'] as String),
        isRead: (map['is_read'] as int) == 1,
        createdAt: map['created_at'] as String,
        artisanId: map['artisan_id'] as int?,
      );
}
