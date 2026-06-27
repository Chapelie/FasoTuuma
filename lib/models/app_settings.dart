class AppSettings {
  const AppSettings({
    this.notificationsEnabled = true,
    this.notifyReviews = true,
    this.notifyPromotions = false,
    this.isLoggedIn = true,
  });

  final bool notificationsEnabled;
  final bool notifyReviews;
  final bool notifyPromotions;
  final bool isLoggedIn;

  AppSettings copyWith({
    bool? notificationsEnabled,
    bool? notifyReviews,
    bool? notifyPromotions,
    bool? isLoggedIn,
  }) =>
      AppSettings(
        notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
        notifyReviews: notifyReviews ?? this.notifyReviews,
        notifyPromotions: notifyPromotions ?? this.notifyPromotions,
        isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      );

  Map<String, String> toMap() => {
        'notifications_enabled': notificationsEnabled ? '1' : '0',
        'notify_reviews': notifyReviews ? '1' : '0',
        'notify_promotions': notifyPromotions ? '1' : '0',
        'is_logged_in': isLoggedIn ? '1' : '0',
      };

  factory AppSettings.fromMap(Map<String, String> map) => AppSettings(
        notificationsEnabled: map['notifications_enabled'] != '0',
        notifyReviews: map['notify_reviews'] != '0',
        notifyPromotions: map['notify_promotions'] == '1',
        isLoggedIn: map['is_logged_in'] != '0',
      );
}
