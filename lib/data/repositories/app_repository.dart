import 'dart:async';
import 'dart:io';

import '../../core/config/api_config.dart';
import '../../core/constants/category_assets.dart';
import '../../core/logging/api_logger.dart';
import '../../models/app_category.dart';
import '../../models/app_notification.dart';
import '../../models/app_settings.dart';
import '../../models/artisan.dart';
import '../../models/business.dart';
import '../../models/user_profile.dart';
import '../../models/user_review.dart';
import '../../models/search_suggestion.dart';
import '../../services/location_service.dart';
import '../api/faso_tuuma_api.dart';
import '../cache/local_cache.dart';
import '../database/app_database.dart';
import '../mappers/metier_mapper.dart';
import 'package:latlong2/latlong.dart';
import 'package:sqflite/sqflite.dart';

/// Données serveur uniquement — cache local pour l'affichage hors-ligne.
class AppRepository {
  AppRepository({
    AppDatabase? database,
    FasoTuumaApi? api,
    LocalCache? cache,
  })  : _database = database ?? AppDatabase.instance,
        _api = api ?? FasoTuumaApi.instance,
        _cache = cache ?? LocalCache();

  final AppDatabase _database;
  final FasoTuumaApi _api;
  final LocalCache _cache;

  List<Map<String, dynamic>> _categoryRaw = [];

  Future<void> init() async {
    await _database.database;
    ApiLogger.auth('Init — serveur ${ApiConfig.apiBase}');
    await _api.restoreSession();
  }

  // ------------------------------------------------------------------ Cache

  Future<List<Artisan>?> _readArtisansCache() async {
    final rows = await _cache.readJsonList(LocalCache.keyArtisans);
    if (rows == null) return null;
    return rows.map(Artisan.fromMap).toList();
  }

  Future<void> _writeArtisansCache(List<Artisan> artisans) async {
    await _cache.writeJsonList(
      LocalCache.keyArtisans,
      artisans.map((a) => a.toCacheMap()).toList(),
    );
  }

  Future<List<AppCategory>?> _readCategoriesCache() async {
    final rows = await _cache.readJsonList(LocalCache.keyCategories);
    if (rows == null) return null;
    return rows.map(AppCategory.fromMap).toList();
  }

  Future<void> _writeCategoriesCache(List<AppCategory> categories) async {
    await _cache.writeJsonList(
      LocalCache.keyCategories,
      categories.map((c) => c.toMap()).toList(),
    );
  }

  // ------------------------------------------------------------------ Artisans

  Future<List<Artisan>> getArtisansCached() async {
    return await _readArtisansCache() ?? [];
  }

  void _syncCategoryContext() {
    if (_categoryRaw.isNotEmpty) {
      MetierMapper.categoryContext = allCategories;
    }
  }

  Future<List<Artisan>> fetchArtisans() async {
    _syncCategoryContext();
    try {
      final position = await _userPosition();
      final list = await _api.listMetiers(
        lat: position?.latitude,
        lng: position?.longitude,
      );
      await _writeArtisansCache(list);
      return list;
    } catch (_) {
      return await _readArtisansCache() ?? [];
    }
  }

  Future<List<Artisan>> getArtisans() => fetchArtisans();

  Future<Artisan?> getArtisanById(int id) async {
    final cacheKey = LocalCache.metierDetailKey(id);
    final cached = await _cache.readJsonList(cacheKey);
    if (cached != null && cached.isNotEmpty) {
      final artisan = Artisan.fromMap(cached.first);
      if (!await _cache.isFresh(cacheKey, _cache.ttlFor(cacheKey))) {
        unawaited(_fetchAndCacheMetierDetail(id));
      }
      return artisan;
    }
    return _fetchAndCacheMetierDetail(id);
  }

  Future<Artisan?> _fetchAndCacheMetierDetail(int id) async {
    try {
      final artisan = await _api.getMetierDetail(id);
      if (artisan != null) {
        await _cache.writeJsonList(
          LocalCache.metierDetailKey(id),
          [artisan.toCacheMap()],
        );
        _mergeArtisanInListCache(artisan);
      }
      return artisan;
    } catch (_) {
      final cached = await _cache.readJsonList(LocalCache.metierDetailKey(id));
      if (cached != null && cached.isNotEmpty) {
        return Artisan.fromMap(cached.first);
      }
      return null;
    }
  }

  void _mergeArtisanInListCache(Artisan artisan) async {
    final list = await _readArtisansCache() ?? [];
    final idx = list.indexWhere((a) => a.id == artisan.id);
    if (idx >= 0) {
      list[idx] = artisan;
    } else {
      list.add(artisan);
    }
    await _writeArtisansCache(list);
  }

  Future<List<Artisan>> searchArtisans({
    String query = '',
    String? categorySlug,
    double? lat,
    double? lng,
    double? radiusKm,
  }) async {
    _syncCategoryContext();
    try {
      final position = await _userPosition();
      final list = await _api.searchMetiers(
        query: query,
        categorySlug: categorySlug,
        lat: lat ?? position?.latitude,
        lng: lng ?? position?.longitude,
        radiusKm: radiusKm,
      );
      if (query.trim().isEmpty && categorySlug == null) {
        await _writeArtisansCache(list);
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  Future<List<Artisan>> semanticSearchArtisans({
    required String query,
    String? categorySlug,
    double? radiusKm,
  }) async {
    try {
      final position = await _userPosition();
      return await _api.semanticSearch(
        query: query,
        categorySlug: categorySlug,
        lat: position?.latitude,
        lng: position?.longitude,
        radiusKm: radiusKm,
      );
    } catch (_) {
      return [];
    }
  }

  Future<List<SearchSuggestion>> fetchSearchSuggestions(String query) async {
    try {
      final raw = await _api.searchSuggest(query);
      return raw.map(SearchSuggestion.fromJson).toList();
    } catch (_) {
      return [];
    }
  }

  // ------------------------------------------------------------------ Categories

  Future<List<AppCategory>> getCategoriesCached() async {
    final cached = await _readCategoriesCache();
    if (cached != null && cached.isNotEmpty) {
      _categoryRaw = cached.map((c) => c.toMap()).toList();
      _syncCategoryContext();
      return AppCategory.withAllRoots(cached);
    }
    return _defaultCategories();
  }

  Future<List<AppCategory>> fetchCategories() async {
    try {
      final list = await _api.getCategories();
      _categoryRaw = list.map((c) => c.toMap()).toList();
      _syncCategoryContext();
      await _writeCategoriesCache(list);
      return AppCategory.withAllRoots(list);
    } catch (_) {
      final cached = await _readCategoriesCache();
      if (cached != null && cached.isNotEmpty) {
        _categoryRaw = cached.map((c) => c.toMap()).toList();
        _syncCategoryContext();
        return AppCategory.withAllRoots(cached);
      }
      return _defaultCategories();
    }
  }

  List<AppCategory> get allCategories =>
      _categoryRaw.map((m) => AppCategory.fromMap(m)).toList();

  List<AppCategory> get leafCategories => CategoryAssets.leaves(allCategories);

  AppCategory? categoryBySlug(String slug) =>
      CategoryAssets.bySlug(allCategories, slug);

  int? categoryIdBySlug(String slug) => categoryBySlug(slug)?.id;

  List<Map<String, dynamic>> get categoryRaw => _categoryRaw;

  List<AppCategory> _defaultCategories() {
    return AppCategory.withAllRoots(const []);
  }

  // ------------------------------------------------------------------ Auth

  Future<UserProfile> login({
    required String phone,
    required String password,
  }) async {
    final session = await _api.login(phone: phone, password: password);
    final settings = await getSettings();
    await saveSettings(settings.copyWith(isLoggedIn: true));
    return session.user;
  }

  Future<UserProfile> register({
    required String firstname,
    required String lastname,
    required String phone,
    required String email,
    required String password,
    String role = 'CLIENT',
  }) async {
    final session = await _api.register(
      firstname: firstname,
      lastname: lastname,
      phone: phone,
      email: email,
      password: password,
      role: role,
    );
    final settings = await getSettings();
    await saveSettings(settings.copyWith(isLoggedIn: true));
    return session.user;
  }

  Future<UserProfile> becomeArtisan() async {
    final session = await _api.becomeArtisan();
    return session.user;
  }

  Future<void> logout() async {
    await _api.logout();
    final settings = await getSettings();
    await saveSettings(settings.copyWith(isLoggedIn: false));
  }

  Future<void> requestPasswordReset({required String phone}) =>
      _api.requestPasswordReset(phone: phone);

  Future<void> confirmPasswordReset({
    required String phone,
    required String code,
    required String newPassword,
  }) =>
      _api.confirmPasswordReset(
        phone: phone,
        code: code,
        newPassword: newPassword,
      );

  Future<bool> hasAuthSession() => _api.isAuthenticated;

  UserProfile? get currentUser => _api.currentUser;

  // ------------------------------------------------------------------ Favorites

  Future<List<Artisan>> getFavoriteArtisansCached() async {
    if (!await _api.isAuthenticated) return [];
    final rows = await _cache.readJsonList(LocalCache.keyFavoriteArtisans);
    if (rows == null) return [];
    return rows.map(Artisan.fromMap).toList();
  }

  Future<List<Artisan>> fetchFavoriteArtisans() async {
    if (!await _api.isAuthenticated) return [];
    try {
      final list = await _api.getFavoriteMetiers();
      await _cache.writeJsonList(
        LocalCache.keyFavoriteArtisans,
        list.map((a) => a.toCacheMap()).toList(),
      );
      return list;
    } catch (_) {
      return getFavoriteArtisansCached();
    }
  }

  Future<Set<int>> getFavoriteIds() async {
    final favorites = await fetchFavoriteArtisans();
    return favorites.map((a) => a.id).whereType<int>().toSet();
  }

  Future<void> toggleFavorite(int artisanId) async {
    if (!await _api.isAuthenticated) return;
    final ids = await _api.getFavoriteIds();
    if (ids.contains(artisanId)) {
      await _api.removeFavorite(artisanId);
    } else {
      await _api.addFavorite(artisanId);
    }
    await _cache.invalidate(LocalCache.keyFavoriteArtisans);
  }

  // ------------------------------------------------------------------ Businesses

  Future<List<Business>> getBusinessesCached({bool? publishedOnly}) async {
    if (!await _api.isAuthenticated || _api.currentUser?.isArtisan != true) {
      return [];
    }
    final rows = await _cache.readJsonList(LocalCache.keyBusinesses);
    if (rows == null) return [];
    return _filterBusinesses(rows.map(Business.fromMap).toList(), publishedOnly);
  }

  Future<List<Business>> fetchBusinesses({bool? publishedOnly}) async {
    if (!await _api.isAuthenticated || _api.currentUser?.isArtisan != true) {
      return [];
    }
    _syncCategoryContext();
    try {
      final list = await _api.listMyMetiers();
      await _cache.writeJsonList(
        LocalCache.keyBusinesses,
        list.map((b) => b.toMap()).toList(),
      );
      return _filterBusinesses(list, publishedOnly);
    } catch (_) {
      return getBusinessesCached(publishedOnly: publishedOnly);
    }
  }

  List<Business> _filterBusinesses(List<Business> list, bool? publishedOnly) {
    if (publishedOnly == true) {
      return list.where((b) => !b.isDraft).toList();
    }
    if (publishedOnly == false) {
      return list.where((b) => b.isDraft).toList();
    }
    return list;
  }

  Future<void> toggleBusinessPublish(int businessId) async {
    if (!await _api.isAuthenticated || _api.currentUser?.isArtisan != true) {
      return;
    }
    final businesses = await fetchBusinesses();
    final matches = businesses.where((b) => b.id == businessId);
    if (matches.isEmpty) return;
    final business = matches.first;
    if (business.isDraft) {
      await _api.publishMetier(businessId);
    } else {
      await _api.unpublishMetier(businessId);
    }
    await _cache.invalidate(LocalCache.keyBusinesses);
  }

  Future<int> insertBusiness(Business business) async {
    if (!await _api.isAuthenticated || _api.currentUser?.isArtisan != true) {
      throw StateError('Compte artisan requis');
    }
    final categoryId = business.categoryId ??
        categoryIdBySlug(business.categorySlug) ??
        categoryIdBySlug(
          MetierMapper.slugForLabel(business.category) ?? business.category,
        );
    final created = await _api.createMetier(
      name: business.name,
      description: business.description,
      location: business.location,
      phone: business.phone,
      categoryIds: categoryId != null ? [categoryId] : null,
      lat: business.latitude,
      lng: business.longitude,
    );
    await _cache.invalidate(LocalCache.keyBusinesses);
    return created.id ?? 0;
  }

  /// Création complète : commerce + photos (couverture + galerie).
  Future<int> insertBusinessFull({
    required Business business,
    File? coverImage,
    List<File> galleryImages = const [],
    List<({String name, String? description, int? priceMin})> services =
        const [],
    List<Map<String, dynamic>>? hours,
  }) async {
    if (!await _api.isAuthenticated || _api.currentUser?.isArtisan != true) {
      throw StateError('Compte artisan requis');
    }

    int? coverFileId;
    if (coverImage != null) {
      coverFileId = await _api.uploadMedia(coverImage);
    }

    final categoryId = business.categoryId ??
        categoryIdBySlug(business.categorySlug) ??
        categoryIdBySlug(
          MetierMapper.slugForLabel(business.category) ?? business.category,
        );

    final created = await _api.createMetier(
      name: business.name,
      description: business.description,
      location: business.location,
      phone: business.phone,
      categoryIds: categoryId != null ? [categoryId] : null,
      coverFileId: coverFileId,
      lat: business.latitude,
      lng: business.longitude,
      sector: business.sector,
      street: business.street,
      addressDescription: business.addressDescription,
    );

    final metierId = created.id;
    if (metierId == null) {
      throw StateError('Commerce créé sans identifiant');
    }

    if (hours != null && hours.isNotEmpty) {
      await _api.replaceMetierHours(metierId, hours);
    }

    var galleryPosition = 0;
    for (final image in galleryImages) {
      final fileId = await _api.uploadMedia(image);
      await _api.addMetierGalleryItem(
        metierId,
        fileId,
        position: galleryPosition++,
      );
    }

    for (final service in services) {
      if (service.name.trim().isEmpty) continue;
      await _api.addMetierService(
        metierId,
        name: service.name,
        description: service.description,
        priceMin: service.priceMin,
      );
    }

    await _cache.invalidate(LocalCache.keyBusinesses);
    return metierId;
  }

  Future<void> updateBusiness(Business business) async {
    if (business.id == null) return;
    if (!await _api.isAuthenticated || _api.currentUser?.isArtisan != true) {
      throw StateError('Compte artisan requis');
    }
    final categoryId = business.categoryId ??
        categoryIdBySlug(business.categorySlug) ??
        categoryIdBySlug(
          MetierMapper.slugForLabel(business.category) ?? business.category,
        );
    await _api.updateMetier(
      id: business.id!,
      name: business.name,
      description: business.description,
      location: business.location,
      phone: business.phone,
      categoryIds: categoryId != null ? [categoryId] : null,
      lat: business.latitude,
      lng: business.longitude,
    );
    await _cache.invalidate(LocalCache.keyBusinesses);
  }

  // ------------------------------------------------------------------ Reviews

  Future<List<UserReview>> getClientReviewsCached() async {
    final rows = await _cache.readJsonList(LocalCache.keyClientReviews);
    if (rows != null) return rows.map(UserReview.fromMap).toList();
    return [];
  }

  Future<List<UserReview>> fetchClientReviews() async {
    if (!await _api.isAuthenticated) return [];
    try {
      final list = await _api.getClientRatings();
      final artisans = await getArtisansCached();
      final enriched = list.map((review) {
        if (review.category.isNotEmpty || review.artisanId == null) {
          return review;
        }
        for (final a in artisans) {
          if (a.id == review.artisanId) {
            return UserReview(
              id: review.id,
              serviceId: review.serviceId,
              artisanId: review.artisanId,
              artisanName: review.artisanName,
              serviceName: review.serviceName,
              category: a.category,
              rating: review.rating,
              comment: review.comment,
              date: review.date,
              status: review.status,
            );
          }
        }
        return review;
      }).toList();
      await _cache.writeJsonList(
        LocalCache.keyClientReviews,
        enriched.map((r) => r.toMap()).toList(),
      );
      return enriched;
    } catch (_) {
      return getClientReviewsCached();
    }
  }

  Future<bool> hasClientReviewedArtisan(int artisanId) async {
    final reviews = await fetchClientReviews();
    return reviews.any((r) => r.artisanId == artisanId);
  }

  Future<bool> hasReviewedMetier(int metierId) async {
    if (!await _api.isAuthenticated) return false;
    try {
      return await _api.hasRatedMetier(metierId);
    } catch (_) {
      return false;
    }
  }

  Future<List<Review>> getMetierPublicReviews(int metierId) async {
    try {
      return await _api.getMetierRatings(metierId);
    } catch (_) {
      return [];
    }
  }

  Future<UserReview> submitMetierReview({
    required int metierId,
    required double rating,
    required String comment,
    required Artisan artisan,
  }) async {
    if (!await _api.isAuthenticated) {
      throw StateError('Connexion requise pour laisser un avis');
    }
    final review = await _api.submitMetierRating(
      metierId: metierId,
      rating: rating,
      comment: comment,
      metierName: artisan.name,
      category: artisan.category,
    );
    await _cache.invalidate(LocalCache.keyClientReviews);
    return review;
  }

  @Deprecated('Use submitMetierReview')
  Future<UserReview> submitServiceReview({
    required int serviceId,
    required double rating,
    required String comment,
    required Artisan artisan,
  }) async {
    if (!await _api.isAuthenticated) {
      throw StateError('Connexion requise pour laisser un avis');
    }
    final review = await _api.submitServiceRating(
      serviceId: serviceId,
      rating: rating,
      comment: comment,
      metierId: artisan.id,
      metierName: artisan.name,
      category: artisan.category,
    );
    await _cache.invalidate(LocalCache.keyClientReviews);
    return review;
  }

  Future<List<Review>> getArtisanReviewsCached() async {
    final rows = await _cache.readJsonList(LocalCache.keyArtisanReviews);
    if (rows != null) return rows.map(Review.fromMap).toList();
    return [];
  }

  Future<List<Review>> fetchArtisanReviews() async {
    if (!await _api.isAuthenticated || _api.currentUser?.isArtisan != true) {
      return [];
    }
    try {
      final businesses = await fetchBusinesses();
      final allReviews = <Review>[];
      for (final b in businesses) {
        if (b.id == null) continue;
        final reviews = await _api.getMetierRatings(b.id!);
        allReviews.addAll(reviews);
      }
      await _cache.writeJsonList(
        LocalCache.keyArtisanReviews,
        allReviews.map((r) => r.toMap()).toList(),
      );
      return allReviews;
    } catch (_) {
      return getArtisanReviewsCached();
    }
  }

  // ------------------------------------------------------------------ Profiles

  Future<UserProfile?> getClientProfile() async {
    if (!await _api.isAuthenticated) return null;
    try {
      return await _api.fetchCurrentUser();
    } catch (_) {
      return _api.currentUser;
    }
  }

  Future<UserProfile?> getArtisanProfile() async {
    if (!await _api.isAuthenticated) return null;
    final user = await getClientProfile();
    if (user?.isArtisan == true) return user;
    return null;
  }

  Future<UserProfile> updateProfile(UserProfile profile) async {
    final updated = await _api.updateProfile(
      firstname: profile.firstname,
      lastname: profile.lastname,
      email: profile.email,
      city: profile.location,
    );
    return updated;
  }

  // ------------------------------------------------------------------ Settings

  Future<AppSettings> getSettings() async {
    final db = await _database.database;
    final rows = await db.query('app_settings');
    final map = {for (final r in rows) r['key']! as String: r['value']! as String};
    final settings = AppSettings.fromMap(map);
    final authenticated = await _api.isAuthenticated;
    return settings.copyWith(isLoggedIn: authenticated);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final db = await _database.database;
    final batch = db.batch();
    for (final entry in settings.toMap().entries) {
      batch.insert(
        'app_settings',
        {'key': entry.key, 'value': entry.value},
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  // ------------------------------------------------------------------ Notifications

  Future<List<AppNotification>> getNotificationsCached() async {
    final rows = await _cache.readJsonList(LocalCache.keyNotifications);
    if (rows != null) return rows.map(AppNotification.fromMap).toList();
    return [];
  }

  Future<List<AppNotification>> fetchNotifications() async {
    if (!await _api.isAuthenticated) return [];
    try {
      final list = await _api.getNotifications();
      await _cache.writeJsonList(
        LocalCache.keyNotifications,
        list.map((n) => n.toMap()).toList(),
      );
      return list;
    } catch (_) {
      return getNotificationsCached();
    }
  }

  Future<int> fetchUnreadNotificationCount() async {
    if (!await _api.isAuthenticated) return 0;
    try {
      return await _api.getUnreadNotificationCount();
    } catch (_) {
      final cached = await getNotificationsCached();
      return cached.where((n) => !n.isRead).length;
    }
  }

  Future<void> markNotificationRead(int id) async {
    if (!await _api.isAuthenticated) return;
    await _api.markNotificationRead(id);
    await _cache.invalidate(LocalCache.keyNotifications);
  }

  Future<void> markAllNotificationsRead() async {
    if (!await _api.isAuthenticated) return;
    await _api.markAllNotificationsRead();
    await _cache.invalidate(LocalCache.keyNotifications);
  }

  Future<LatLng?> _userPosition() async {
    try {
      return await LocationService.getCurrentPosition();
    } catch (_) {
      return null;
    }
  }
}
