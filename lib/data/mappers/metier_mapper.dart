import '../../core/config/api_config.dart';
import '../../core/constants/category_assets.dart';
import '../../models/app_category.dart';
import '../../models/artisan.dart';
import '../../models/business.dart';
import '../../models/metier_service.dart';

/// Convertit les réponses JSON de l'API `/api/metiers` en modèles Flutter.
abstract final class MetierMapper {
  MetierMapper._();

  static List<AppCategory> _categoryContext = const [];

  static set categoryContext(List<AppCategory> categories) {
    _categoryContext = categories;
  }

  static const _slugToLabel = {
    'mecanicien-auto': 'Mécanicien',
    'mecanicien-moto': 'Mécanicien',
    'vulcanisateur': 'Mécanicien',
    'couturier': 'Couturier',
    'brodeur': 'Couturier',
    'cordonnier': 'Couturier',
    'coiffeur': 'Coiffeur',
    'estheticienne': 'Coiffeur',
    'soudeur': 'Soudeur',
    'ferronnier': 'Soudeur',
    'electricien-batiment': 'Électricien',
    'reparateur-telephone': 'Électricien',
    'frigoriste': 'Électricien',
    'plombier': 'Plombier',
    'macon': 'Plombier',
    'peintre-batiment': 'Plombier',
    'carreleur': 'Plombier',
  };

  static const _labelToSlug = {
    'Mécanicien': 'mecanicien-auto',
    'Couturier': 'couturier',
    'Coiffeur': 'coiffeur',
    'Soudeur': 'soudeur',
    'Électricien': 'electricien-batiment',
    'Plombier': 'plombier',
  };

  static String? slugForLabel(String? label) {
    if (label == null || label == 'Tous') return null;
    return _labelToSlug[label];
  }

  static String? primarySlugFromJson(dynamic categories) {
    if (categories is! Iterable || categories.isEmpty) return null;
    final first = categories.first;
    if (first is Map) {
      final slug = first['slug'];
      if (slug != null && slug.toString().isNotEmpty) {
        return slug.toString();
      }
    }
    if (first is String && first.isNotEmpty) return first;
    return null;
  }

  static String categoryFromSlugs(
    dynamic categories, {
    List<AppCategory> all = const [],
  }) {
    final slug = primarySlugFromJson(categories);
    if (slug == null) return 'Artisan';
    final match = CategoryAssets.bySlug(all, slug);
    if (match != null) return match.name;
    return _slugToLabel[slug] ?? _humanizeSlug(slug);
  }

  static int? categoryIdFromSlugs(
    dynamic categories, {
    List<AppCategory> all = const [],
  }) {
    final slug = primarySlugFromJson(categories);
    if (slug == null) return null;
    return CategoryAssets.bySlug(all, slug)?.id;
  }

  static String _humanizeSlug(String slug) {
    if (slug.isEmpty) return 'Artisan';
    final parts = slug.split('-');
    if (parts.isEmpty) return slug;
    final first = parts.first;
    return '${first[0].toUpperCase()}${first.substring(1)}';
  }

  static String resolveMediaUrl(String? url) {
    if (url == null || url.trim().isEmpty) return '';
    final trimmed = url.trim();
    if (trimmed.startsWith('http')) return trimmed;
    if (trimmed.startsWith('/')) return '${ApiConfig.baseUrl}$trimmed';
    return trimmed;
  }

  static String formatInstant(dynamic value) {
    if (value == null) return 'Récemment';
    final text = value.toString();
    try {
      final dt = DateTime.parse(text).toLocal();
      final now = DateTime.now();
      final diff = now.difference(dt);
      if (diff.inMinutes < 60) return 'Il y a ${diff.inMinutes} min';
      if (diff.inHours < 24) return 'Il y a ${diff.inHours} h';
      if (diff.inDays < 7) return 'Il y a ${diff.inDays} j';
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return text;
    }
  }

  static List<MetierService> servicesFromJson(dynamic raw) {
    if (raw is! List) return const [];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(MetierService.fromJson)
        .where((s) => s.active)
        .toList();
  }

  static int? categoryIdForLabel(
    String label,
    List<Map<String, dynamic>> categories,
  ) {
    if (label.isEmpty || label == 'Tous') return null;
    final slug = slugForLabel(label);
    if (slug == null) return null;
    for (final cat in categories) {
      if (cat['slug'] == slug) return (cat['id'] as num?)?.toInt();
    }
    return null;
  }

  static String formatDistance(double? km) {
    if (km == null) return '—';
    if (km < 1) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(1).replaceAll('.', ',')} km';
  }

  static String formatLocation(Map<String, dynamic> json) {
    final fromAddress = _locationFromAddress(json['address']);
    if (fromAddress != null) return fromAddress;
    final district = json['district'] as String?;
    final city = json['city'] as String?;
    if (district != null &&
        district.isNotEmpty &&
        city != null &&
        city.isNotEmpty) {
      return '$district, $city';
    }
    if (district != null && district.isNotEmpty) return district;
    if (city != null && city.isNotEmpty) return city;
    return 'Ouagadougou';
  }

  static String? _locationFromAddress(dynamic address) {
    if (address is! Map<String, dynamic>) return null;
    final district = address['district'] as String?;
    final city = address['city'] as String?;
    if (district != null &&
        district.isNotEmpty &&
        city != null &&
        city.isNotEmpty) {
      return '$district, $city';
    }
    if (district != null && district.isNotEmpty) return district;
    if (city != null && city.isNotEmpty) return city;
    return null;
  }

  static String formatHours(List<dynamic>? hours) {
    if (hours == null || hours.isEmpty) return 'Sur rendez-vous';

    const order = [
      'MONDAY',
      'TUESDAY',
      'WEDNESDAY',
      'THURSDAY',
      'FRIDAY',
      'SATURDAY',
      'SUNDAY',
    ];
    const labels = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];

    final open = <int, String>{};
    for (final raw in hours) {
      if (raw is! Map<String, dynamic> || raw['open'] != true) continue;
      final day = raw['day']?.toString();
      final idx = order.indexOf(day ?? '');
      if (idx < 0) continue;
      final range =
          '${_formatHour(raw['openHour']?.toString())} - ${_formatHour(raw['closeHour']?.toString())}';
      if (range.trim().isEmpty || range == ' - ') continue;
      open[idx] = range;
    }
    if (open.isEmpty) return 'Fermé';

    final rangeCounts = <String, int>{};
    for (final range in open.values) {
      rangeCounts[range] = (rangeCounts[range] ?? 0) + 1;
    }
    final mainRange =
        rangeCounts.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    final dayIndices = open.entries
        .where((e) => e.value == mainRange)
        .map((e) => e.key)
        .toList()
      ..sort();

    final dayRange = dayIndices.length == 1
        ? labels[dayIndices.first]
        : dayIndices.last - dayIndices.first == dayIndices.length - 1
            ? '${labels[dayIndices.first]} - ${labels[dayIndices.last]}'
            : dayIndices.map((i) => labels[i]).join(', ');
    return '$dayRange • $mainRange';
  }

  static String _formatHour(String? value) {
    if (value == null || value.isEmpty) return '';
    final parts = value.split(':');
    if (parts.length < 2) return value;
    final hour = int.tryParse(parts[0]) ?? 0;
    return '${hour}h${parts[1]}';
  }

  static List<String> galleryUrlsFromJson(dynamic gallery) {
    if (gallery is! List) return const [];
    return gallery
        .whereType<Map<String, dynamic>>()
        .map((g) => resolveMediaUrl(g['url'] as String?))
        .where((url) => url.isNotEmpty)
        .toList();
  }

  static ({double rating, int count}) aggregateServiceRatings(
    List<dynamic> services,
  ) {
    var weighted = 0.0;
    var count = 0;
    for (final raw in services) {
      if (raw is! Map<String, dynamic>) continue;
      final rc = (raw['ratingCount'] as num?)?.toInt() ?? 0;
      if (rc <= 0) continue;
      final avg = (raw['ratingAvg'] as num?)?.toDouble() ?? 0;
      weighted += avg * rc;
      count += rc;
    }
    if (count == 0) return (rating: 0.0, count: 0);
    return (rating: weighted / count, count: count);
  }

  static Artisan summaryToArtisan(
    Map<String, dynamic> json, {
    List<AppCategory>? categories,
  }) {
    final cats = categories ?? _categoryContext;
    final slug = primarySlugFromJson(json['categories']);
    final category = categoryFromSlugs(json['categories'], all: cats);
    final lat = (json['gpsLat'] as num?)?.toDouble() ?? 12.3714;
    final lng = (json['gpsLng'] as num?)?.toDouble() ?? -1.5197;
    final ratingAvg = (json['ratingAvg'] as num?)?.toDouble() ?? 0;
    final ratingCount = (json['ratingCount'] as num?)?.toInt() ?? 0;
    return Artisan(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String? ?? 'Commerce',
      category: category,
      rating: double.parse(ratingAvg.toStringAsFixed(1)),
      reviewCount: ratingCount,
      distance: formatDistance((json['distanceKm'] as num?)?.toDouble()),
      location: formatLocation(json),
      latitude: lat,
      longitude: lng,
      imageUrl: resolveMediaUrl(json['coverUrl'] as String?),
      fallbackColor: CategoryAssets.colorForSlug(slug ?? ''),
      fallbackIcon: CategoryAssets.iconForSlug(slug ?? ''),
    );
  }

  static Artisan detailToArtisan(
    Map<String, dynamic> json, {
    List<AppCategory>? categories,
  }) {
    final base = summaryToArtisan(json, categories: categories);
    final services = json['services'] as List<dynamic>? ?? [];
    final ratingAvg = (json['ratingAvg'] as num?)?.toDouble() ?? base.rating;
    final ratingCount = (json['ratingCount'] as num?)?.toInt() ?? base.reviewCount;
    final phones = json['phones'] as List<dynamic>? ?? [];
    var phone = '';
    if (phones.isNotEmpty && phones.first is Map) {
      phone = (phones.first as Map)['number']?.toString() ?? '';
    }
    return base.copyWith(
      rating: double.parse(ratingAvg.toStringAsFixed(1)),
      reviewCount: ratingCount,
      phone: phone,
      description: json['description'] as String? ?? '',
      addressDescription: json['addressDescription'] as String? ?? '',
      hoursSummary: formatHours(json['hours'] as List<dynamic>?),
      galleryUrls: galleryUrlsFromJson(json['gallery']),
      location: formatLocation(json),
      services: servicesFromJson(services),
    );
  }

  static Business summaryToBusiness(
    Map<String, dynamic> json, {
    bool? publishedOverride,
    List<AppCategory>? categories,
  }) {
    final cats = categories ?? _categoryContext;
    final slug = primarySlugFromJson(json['categories']);
    final category = categoryFromSlugs(json['categories'], all: cats);
    final categoryId = categoryIdFromSlugs(json['categories'], all: cats);
    final published = publishedOverride ?? json['published'] == true;
    return Business(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String? ?? 'Commerce',
      category: category,
      categoryId: categoryId,
      categorySlug: slug ?? '',
      location: formatLocation(json),
      status: published ? 'Publié' : 'Brouillon',
      isDraft: !published,
      imageUrl: resolveMediaUrl(json['coverUrl'] as String?),
      phone: '',
      description: json['description'] as String? ?? '',
      latitude: (json['gpsLat'] as num?)?.toDouble(),
      longitude: (json['gpsLng'] as num?)?.toDouble(),
      fallbackColor: CategoryAssets.colorForSlug(slug ?? ''),
      fallbackIcon: CategoryAssets.iconForSlug(slug ?? ''),
    );
  }

  static Business detailToBusiness(
    Map<String, dynamic> json, {
    List<AppCategory>? categories,
  }) {
    final phones = json['phones'] as List<dynamic>? ?? [];
    var phone = '';
    if (phones.isNotEmpty && phones.first is Map) {
      phone = (phones.first as Map)['number']?.toString() ?? '';
    }
    return summaryToBusiness(json, categories: categories).copyWith(
      phone: phone,
      description: json['description'] as String? ?? '',
      isDraft: json['published'] != true,
      status: json['published'] == true ? 'Publié' : 'Brouillon',
    );
  }

  static List<Map<String, dynamic>> pageContent(dynamic pageJson) {
    if (pageJson is! Map<String, dynamic>) return [];
    final content = pageJson['content'];
    if (content is! List) return [];
    return content.whereType<Map<String, dynamic>>().toList();
  }
}
