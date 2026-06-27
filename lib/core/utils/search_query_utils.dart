/// Nettoyage des requêtes issues de la reconnaissance vocale.
abstract final class SearchQueryUtils {
  SearchQueryUtils._();

  static const _prefixes = [
    'je cherche un ',
    'je cherche une ',
    'je cherche des ',
    'je veux un ',
    'je veux une ',
    'je voudrais un ',
    'je voudrais une ',
    'trouver un ',
    'trouver une ',
    'besoin d un ',
    'besoin d une ',
    'besoin de ',
    'cherche un ',
    'cherche une ',
    'cherche des ',
  ];

  static const _suffixPattern =
      r'\s+(pres de moi|a ouagadougou|au burkina|dans le quartier)$';

  /// Extrait une requête exploitable pour `/search` et `/search/semantic`.
  static String normalizeSpeech(String raw) {
    var q = _normalize(raw.trim());
    if (q.isEmpty) return raw.trim();

    for (final prefix in _prefixes) {
      if (q.startsWith(prefix)) {
        q = q.substring(prefix.length).trim();
        break;
      }
    }

    q = q.replaceAll(RegExp(_suffixPattern), '').trim();
    return q.isEmpty ? raw.trim() : q;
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
        .replaceAll('ç', 'c')
        .replaceAll('’', ' ')
        .replaceAll("'", ' ');
  }
}
