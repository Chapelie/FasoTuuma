/// Durées de confiance du cache local (stale-while-revalidate).
abstract final class CacheConfig {
  CacheConfig._();

  static const artisansTtl = Duration(minutes: 15);
  static const categoriesTtl = Duration(hours: 24);
  static const favoritesTtl = Duration(minutes: 10);
  static const notificationsTtl = Duration(minutes: 5);
  static const reviewsTtl = Duration(minutes: 10);
  static const businessesTtl = Duration(minutes: 10);
  static const metierDetailTtl = Duration(minutes: 30);
}
