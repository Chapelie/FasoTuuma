import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'proxiartisan.db');

    return openDatabase(
      path,
      version: 9,
      onCreate: (db, version) async {
        await _createTables(db);
        await _seedSettings(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) await _createSettingsTable(db);
        if (oldVersion < 3) await _createNotificationsTable(db);
        if (oldVersion < 8) await _createCacheTable(db);
        if (oldVersion < 9) await _purgeDemoData(db);
        await _seedSettings(db);
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await _createSettingsTable(db);
    await _createCacheTable(db);
  }

  Future<void> _createCacheTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS cache_entries (
        key TEXT PRIMARY KEY,
        payload TEXT NOT NULL,
        fetched_at INTEGER NOT NULL
      )
    ''');
  }

  Future<void> _createSettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  /// Tables héritées — conservées pour migrations, vidées à la v9.
  Future<void> _createNotificationsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        type TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        artisan_id INTEGER
      )
    ''');
  }

  Future<void> _seedSettings(Database db) async {
    const defaults = {
      'notifications_enabled': '1',
      'notify_reviews': '1',
      'notify_promotions': '0',
      'is_logged_in': '0',
    };
    for (final entry in defaults.entries) {
      await db.insert(
        'app_settings',
        {'key': entry.key, 'value': entry.value},
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }

  /// Supprime toutes les données de démo (seed local).
  Future<void> _purgeDemoData(Database db) async {
    for (final table in [
      'artisans',
      'favorites',
      'client_reviews',
      'businesses',
      'artisan_reviews',
      'user_profiles',
      'notifications',
    ]) {
      try {
        await db.delete(table);
      } catch (_) {}
    }
    await db.delete('cache_entries');
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
