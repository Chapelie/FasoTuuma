import 'dart:io';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// Cache disque des images réseau — évite les re-téléchargements sur le mobile.
abstract final class AppImageCache {
  AppImageCache._();

  static const _managerKey = 'fasoTuumaImageCache';

  static final CacheManager instance = CacheManager(
    Config(
      _managerKey,
      stalePeriod: const Duration(days: 30),
      maxNrOfCacheObjects: 800,
      repo: JsonCacheInfoRepository(databaseName: _managerKey),
    ),
  );

  /// Clé stable : même image même cache même si l'URL varie légèrement.
  static String cacheKeyFor(String resolvedUrl) {
    final apiMatch = RegExp(r'/api/media/(\d+)').firstMatch(resolvedUrl);
    if (apiMatch != null) return 'media-${apiMatch.group(1)}';

    try {
      final uri = Uri.parse(resolvedUrl);
      if (uri.path.isNotEmpty && uri.path != '/') {
        return 'media-path${uri.path}';
      }
    } catch (_) {}

    return resolvedUrl;
  }

  /// Retourne le fichier local s'il existe déjà, sans requête réseau.
  static Future<File?> cachedFile(String resolvedUrl) async {
    if (resolvedUrl.isEmpty) return null;
    final key = cacheKeyFor(resolvedUrl);
    final info = await instance.getFileFromCache(key);
    if (info != null && info.file.existsSync()) {
      return info.file;
    }
    return null;
  }
}
