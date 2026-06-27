import 'dart:convert';

import 'package:sqflite/sqflite.dart';

import '../../core/config/cache_config.dart';
import '../database/app_database.dart';

/// Cache SQLite — afficher immédiatement les données déjà récupérées,
/// puis rafraîchir depuis le réseau en arrière-plan.
class LocalCache {
  LocalCache({AppDatabase? database})
      : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<bool> isFresh(String key, Duration ttl) async {
    final db = await _database.database;
    final rows = await db.query(
      'cache_entries',
      columns: ['fetched_at'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return false;
    final fetchedAt = rows.first['fetched_at'] as int?;
    if (fetchedAt == null) return false;
    return DateTime.now().millisecondsSinceEpoch - fetchedAt <
        ttl.inMilliseconds;
  }

  Future<List<Map<String, dynamic>>?> readJsonList(String key) async {
    final db = await _database.database;
    final rows = await db.query(
      'cache_entries',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    try {
      final decoded = jsonDecode(rows.first['payload'] as String);
      if (decoded is! List) return null;
      return decoded.whereType<Map>().map(Map<String, dynamic>.from).toList();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> readJsonObject(String key) async {
    final db = await _database.database;
    final rows = await db.query(
      'cache_entries',
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    try {
      final decoded = jsonDecode(rows.first['payload'] as String);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  Future<void> writeJsonList(String key, List<Map<String, Object?>> items) async {
    final db = await _database.database;
    await db.insert(
      'cache_entries',
      {
        'key': key,
        'payload': jsonEncode(items),
        'fetched_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> writeJsonObject(String key, Map<String, Object?> object) async {
    final db = await _database.database;
    await db.insert(
      'cache_entries',
      {
        'key': key,
        'payload': jsonEncode(object),
        'fetched_at': DateTime.now().millisecondsSinceEpoch,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> invalidate(String key) async {
    final db = await _database.database;
    await db.delete('cache_entries', where: 'key = ?', whereArgs: [key]);
  }

  static const keyArtisans = 'artisans';
  static const keyCategories = 'categories';
  static const keyFavoriteArtisans = 'favorite_artisans';
  static const keyFavoriteIds = 'favorite_ids';
  static const keyClientReviews = 'client_reviews';
  static const keyArtisanReviews = 'artisan_reviews';
  static const keyBusinesses = 'businesses';
  static const keyNotifications = 'notifications';

  static String metierDetailKey(int id) => 'metier_detail_$id';

  Duration ttlFor(String key) {
    if (key.startsWith('metier_detail_')) return CacheConfig.metierDetailTtl;
    switch (key) {
      case keyArtisans:
        return CacheConfig.artisansTtl;
      case keyCategories:
        return CacheConfig.categoriesTtl;
      case keyFavoriteArtisans:
      case keyFavoriteIds:
        return CacheConfig.favoritesTtl;
      case keyNotifications:
        return CacheConfig.notificationsTtl;
      case keyClientReviews:
      case keyArtisanReviews:
        return CacheConfig.reviewsTtl;
      case keyBusinesses:
        return CacheConfig.businessesTtl;
      default:
        return const Duration(minutes: 10);
    }
  }
}
