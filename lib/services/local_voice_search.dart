import 'package:latlong2/latlong.dart';

import '../core/utils/geo_utils.dart';
import '../models/artisan.dart';
import 'intent_catalog.dart';

/// Recherche locale d'artisans/commerces à partir d'une phrase vocale.
class LocalVoiceSearch {
  LocalVoiceSearch._();

  static List<Artisan> findNearby({
    required List<Artisan> artisans,
    required String spokenText,
    VoiceIntentMatch? intent,
    LatLng? userPosition,
  }) {
    final query = spokenText.trim();
    if (query.isEmpty && intent == null) return const [];

    final category =
        intent != null ? IntentCatalog.categoryForIntent(intent.intentId) : null;
    final tokens = _tokensFrom(query);

    if (intent != null) {
      tokens.addAll(IntentCatalog.byId(intent.intentId)?.keywords ?? []);
    }

    var results = artisans.where((artisan) {
      if (!artisan.isActive) return false;
      return _matches(artisan, category: category, tokens: tokens, query: query);
    }).toList(growable: false);

    if (results.isEmpty && category != null) {
      results = artisans
          .where((a) => a.isActive && a.category == category)
          .toList(growable: false);
    }

    if (userPosition != null) {
      results = sortArtisansByDistance(results, userPosition);
    }

    return results;
  }

  static bool _matches(
    Artisan artisan, {
    required String? category,
    required List<String> tokens,
    required String query,
  }) {
    if (category != null && artisan.category == category) return true;

    final haystack = _normalize(
      '${artisan.name} ${artisan.category} ${artisan.location} ${artisan.description}',
    );
    final normalizedQuery = _normalize(query);

    if (normalizedQuery.length >= 3 && haystack.contains(normalizedQuery)) {
      return true;
    }

    for (final token in tokens) {
      if (token.length >= 3 && haystack.contains(token)) return true;
    }

    return false;
  }

  static List<String> _tokensFrom(String text) {
    return _normalize(text)
        .split(RegExp(r'[^a-z0-9]+'))
        .where((t) => t.length >= 3)
        .toSet()
        .toList(growable: false);
  }

  static String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('ù', 'u')
        .replaceAll('ô', 'o')
        .replaceAll('î', 'i')
        .replaceAll('ç', 'c');
  }
}
