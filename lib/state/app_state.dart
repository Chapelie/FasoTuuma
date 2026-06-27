import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../core/config/api_config.dart';
import '../core/logging/api_logger.dart';
import '../data/api/api_client.dart';
import '../models/app_category.dart';
import '../models/app_notification.dart';
import '../models/app_settings.dart';
import '../data/repositories/app_repository.dart';
import '../models/artisan.dart';
import '../models/business.dart';
import '../models/user_profile.dart';
import '../models/user_review.dart';
import '../core/utils/search_query_utils.dart';
import '../models/search_suggestion.dart';
import '../services/intent_catalog.dart';

class AppState extends ChangeNotifier {
  AppState(this._repository);

  final AppRepository _repository;

  bool isInitialLoading = true;
  bool isRefreshing = false;
  List<Artisan> artisans = [];
  List<Artisan> favoriteArtisansList = [];
  List<AppCategory> categories = [];
  List<AppCategory> categoriesAll = [];
  Set<int> favoriteIds = {};
  List<UserReview> clientReviews = [];
  List<Business> businesses = [];
  List<Review> artisanReviews = [];
  final Map<int, List<Review>> publicReviewsByMetier = {};
  UserProfile? clientProfile;
  UserProfile? artisanProfile;
  AppSettings settings = const AppSettings();
  List<AppNotification> notifications = [];

  List<Artisan>? _cachedFavoriteArtisans;

  int unreadNotificationCount = 0;

  Future<void> init() async {
    await _repository.init();
    await refresh(isInitial: true);
  }

  /// Recharge : cache local d'abord (affichage instantané), puis réseau.
  Future<void> refresh({bool isInitial = false}) async {
    if (isInitial) {
      isInitialLoading = true;
      notifyListeners();
    } else {
      isRefreshing = true;
      notifyListeners();
    }

    settings = await _repository.getSettings();

    // Phase 1 — confiance au cache local
    artisans = await _repository.getArtisansCached();
    categories = await _repository.getCategoriesCached();
    categoriesAll = _repository.allCategories;
    if (isLoggedIn) {
      favoriteArtisansList = await _repository.getFavoriteArtisansCached();
      favoriteIds = favoriteArtisansList.map((a) => a.id).whereType<int>().toSet();
      clientReviews = await _repository.getClientReviewsCached();
      businesses = await _repository.getBusinessesCached();
      artisanReviews = await _repository.getArtisanReviewsCached();
      notifications = await _repository.getNotificationsCached();
      clientProfile = await _repository.getClientProfile();
      artisanProfile = await _repository.getArtisanProfile();
    }

    _cachedFavoriteArtisans = null;
    isInitialLoading = false;
    notifyListeners();

    // Phase 2 — rafraîchissement réseau en arrière-plan
    await _refreshFromNetwork(isInitial: isInitial);
  }

  Future<void> _refreshFromNetwork({bool isInitial = false}) async {
    try {
      artisans = await _repository.fetchArtisans();
      categories = await _repository.fetchCategories();
      categoriesAll = _repository.allCategories;

      if (isLoggedIn) {
        favoriteArtisansList = await _repository.fetchFavoriteArtisans();
        favoriteIds = favoriteArtisansList.map((a) => a.id).whereType<int>().toSet();
        clientReviews = await _repository.fetchClientReviews();
        businesses = await _repository.fetchBusinesses();
        artisanReviews = await _repository.fetchArtisanReviews();
        notifications = await _repository.fetchNotifications();
        unreadNotificationCount = await _repository.fetchUnreadNotificationCount();
        clientProfile = await _repository.getClientProfile();
        artisanProfile = await _repository.getArtisanProfile();
      } else {
        unreadNotificationCount = 0;
      }
    } catch (_) {
      // Conserver les données cache déjà affichées
    }

    _cachedFavoriteArtisans = null;
    isRefreshing = false;
    notifyListeners();
  }

  List<Artisan> get favoriteArtisans {
    if (favoriteArtisansList.isNotEmpty) return favoriteArtisansList;
    _cachedFavoriteArtisans ??= artisans
        .where((a) => a.id != null && favoriteIds.contains(a.id))
        .toList(growable: false);
    return _cachedFavoriteArtisans!;
  }

  bool isFavorite(int? artisanId) =>
      artisanId != null && favoriteIds.contains(artisanId);

  Future<bool> toggleFavorite(int artisanId) async {
    if (!isLoggedIn) return false;
    final wasFavorite = favoriteIds.contains(artisanId);
    await _repository.toggleFavorite(artisanId);
    favoriteArtisansList = await _repository.fetchFavoriteArtisans();
    favoriteIds = favoriteArtisansList.map((a) => a.id).whereType<int>().toSet();
    _cachedFavoriteArtisans = null;
    notifyListeners();
    return !wasFavorite;
  }

  List<AppCategory> get leafCategories => _repository.leafCategories;

  /// Recherche API (réseau) avec fallback cache local.
  Future<List<Artisan>> searchArtisansRemote({
    String query = '',
    String? categorySlug,
    double? radiusKm,
  }) async {
    return _repository.searchArtisans(
      query: query,
      categorySlug: categorySlug,
      radiusKm: radiusKm,
    );
  }

  /// Recherche sémantique (voice intent).
  Future<List<Artisan>> semanticSearch(String query) =>
      _repository.semanticSearchArtisans(query: query);

  /// Recherche vocale : sémantique API puis repli mots-clés, avec catégorie GPS.
  Future<List<Artisan>> searchByVoice(
    String rawText, {
    VoiceIntentMatch? intent,
  }) async {
    final cleaned = SearchQueryUtils.normalizeSpeech(rawText);
    final query = cleaned.isNotEmpty ? cleaned : rawText.trim();
    if (query.isEmpty && intent == null) return const [];

    final categorySlug =
        intent != null ? IntentCatalog.slugForIntent(intent.intentId) : null;

    var results = await _repository.semanticSearchArtisans(
      query: query,
      categorySlug: categorySlug,
    );

    if (results.isEmpty) {
      results = await _repository.searchArtisans(
        query: query,
        categorySlug: categorySlug,
      );
    }

    return results;
  }

  Future<List<SearchSuggestion>> fetchSearchSuggestions(String query) =>
      _repository.fetchSearchSuggestions(query);

  /// Filtre en mémoire sur les artisans déjà chargés.
  List<Artisan> searchArtisans({
    String query = '',
    String? category,
  }) {
    final q = query.trim().toLowerCase();
    return artisans.where((a) {
      final matchesQuery = q.isEmpty ||
          a.name.toLowerCase().contains(q) ||
          a.category.toLowerCase().contains(q) ||
          a.location.toLowerCase().contains(q);
      final matchesCategory = category == null ||
          category == 'Tous' ||
          a.category == category;
      return matchesQuery && matchesCategory;
    }).toList(growable: false);
  }

  Artisan? artisanById(int id) {
    for (final a in artisans) {
      if (a.id == id) return a;
    }
    return null;
  }

  Future<Artisan?> getArtisanById(int id) async {
    final artisan = await _repository.getArtisanById(id);
    if (artisan != null) {
      final idx = artisans.indexWhere((a) => a.id == id);
      if (idx >= 0) {
        artisans = [...artisans]..[idx] = artisan;
      } else {
        artisans = [...artisans, artisan];
      }
      notifyListeners();
    }
    return artisan;
  }

  void mergeArtisan(Artisan artisan) {
    if (artisan.id == null) return;
    final idx = artisans.indexWhere((a) => a.id == artisan.id);
    if (idx >= 0) {
      artisans = [...artisans]..[idx] = artisan;
    } else {
      artisans = [...artisans, artisan];
    }
    notifyListeners();
  }

  Future<String?> toggleBusinessPublish(int businessId) async {
    try {
      await _repository.toggleBusinessPublish(businessId);
      businesses = await _repository.fetchBusinesses();
      artisans = await _repository.fetchArtisans();
      _cachedFavoriteArtisans = null;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Publication impossible. Réessayez.';
    }
  }

  Future<String?> addBusiness(Business business) async {
    try {
      await _repository.insertBusiness(business);
      businesses = await _repository.fetchBusinesses();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on StateError catch (e) {
      return e.message;
    } catch (_) {
      return 'Enregistrement impossible. Réessayez.';
    }
  }

  Future<String?> addBusinessFull({
    required Business business,
    File? coverImage,
    List<File> galleryImages = const [],
    List<({String name, String? description, int? priceMin})> services =
        const [],
    List<Map<String, dynamic>>? hours,
  }) async {
    try {
      await _repository.insertBusinessFull(
        business: business,
        coverImage: coverImage,
        galleryImages: galleryImages,
        services: services,
        hours: hours,
      );
      businesses = await _repository.fetchBusinesses();
      artisans = await _repository.fetchArtisans();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on StateError catch (e) {
      return e.message;
    } catch (_) {
      return 'Enregistrement impossible. Réessayez.';
    }
  }

  Future<String?> updateBusiness(Business business) async {
    try {
      await _repository.updateBusiness(business);
      businesses = await _repository.fetchBusinesses();
      artisans = await _repository.fetchArtisans();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on StateError catch (e) {
      return e.message;
    } catch (_) {
      return 'Mise à jour impossible. Réessayez.';
    }
  }

  List<UserReview> reviewsForArtisan(int artisanId) =>
      clientReviews
          .where((r) => r.artisanId == artisanId)
          .toList(growable: false);

  List<Review> publicReviewsForMetier(int metierId) =>
      publicReviewsByMetier[metierId] ?? const [];

  Future<List<Review>> loadPublicReviews(int metierId) async {
    final reviews = await _repository.getMetierPublicReviews(metierId);
    publicReviewsByMetier[metierId] = reviews;
    notifyListeners();
    return reviews;
  }

  Future<void> refreshClientReviews() async {
    if (!isLoggedIn) return;
    clientReviews = await _repository.fetchClientReviews();
    notifyListeners();
  }

  Future<void> refreshArtisanReviews() async {
    if (!isLoggedIn || clientProfile?.isArtisan != true) return;
    artisanReviews = await _repository.fetchArtisanReviews();
    notifyListeners();
  }

  bool hasReviewedArtisan(int artisanId) =>
      clientReviews.any((r) => r.artisanId == artisanId);

  Future<String?> submitReview({
    required Artisan artisan,
    required double rating,
    required String comment,
  }) async {
    if (!isLoggedIn) return 'Connexion requise';
    if (artisan.id == null) return 'Commerce introuvable';

    try {
      await _repository.submitMetierReview(
        metierId: artisan.id!,
        rating: rating,
        comment: comment,
        artisan: artisan,
      );

      clientReviews = await _repository.fetchClientReviews();
      await loadPublicReviews(artisan.id!);
      final updated = await _repository.getArtisanById(artisan.id!);
      if (updated != null) mergeArtisan(updated);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } on StateError catch (e) {
      return e.message;
    } catch (_) {
      return 'Impossible d\'envoyer votre avis. Réessayez.';
    }
  }

  List<Business> businessesByDraft(bool draft) =>
      businesses.where((b) => b.isDraft == draft).toList(growable: false);

  int get publishedCount => businesses.where((b) => !b.isDraft).length;
  int get draftCount => businesses.where((b) => b.isDraft).length;

  List<Review> get recentArtisanReviews =>
      artisanReviews.take(2).toList(growable: false);

  double get averageArtisanRating {
    if (artisanReviews.isEmpty) return 0;
    return artisanReviews.map((r) => r.rating).reduce((a, b) => a + b) /
        artisanReviews.length;
  }

  bool get isLoggedIn => settings.isLoggedIn;

  /// Données réservées aux utilisateurs connectés.
  void _ensureLoggedIn() {
    if (!isLoggedIn) {
      throw StateError('Authentification requise');
    }
  }

  /// Inscription puis connexion automatique.
  Future<String?> registerWithCredentials({
    required String firstname,
    required String lastname,
    required String phone,
    required String email,
    required String password,
    String role = 'CLIENT',
  }) async {
    try {
      final profile = await _repository.register(
        firstname: firstname,
        lastname: lastname,
        phone: phone,
        email: email,
        password: password,
        role: role,
      );
      clientProfile = profile;
      if (profile.isArtisan) artisanProfile = profile;
      settings = settings.copyWith(isLoggedIn: true);
      await refresh();
      return null;
    } on ApiException catch (e) {
      if (e.statusCode == 409 || e.message.toLowerCase().contains('exist')) {
        return 'Ce téléphone ou cet email est déjà utilisé.';
      }
      return e.message;
    } catch (_) {
      return 'Inscription impossible. Vérifiez le réseau.';
    }
  }

  /// Active le rôle artisan sur le compte connecté.
  Future<String?> becomeArtisan() async {
    _ensureLoggedIn();
    try {
      final profile = await _repository.becomeArtisan();
      clientProfile = profile;
      artisanProfile = profile;
      businesses = await _repository.fetchBusinesses();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Impossible d\'activer l\'espace artisan. Réessayez.';
    }
  }

  /// Connexion API (téléphone + mot de passe).
  Future<String?> loginWithCredentials({
    required String phone,
    required String password,
  }) async {
    ApiLogger.auth('AppState.login → phone=${phone.trim()} base=${ApiConfig.apiBase}');
    try {
      final profile = await _repository.login(phone: phone, password: password);
      clientProfile = profile;
      if (profile.isArtisan) artisanProfile = profile;
      settings = settings.copyWith(isLoggedIn: true);
      await refresh();
      ApiLogger.auth('AppState.login OK → ${profile.name}');
      return null;
    } on ApiException catch (e) {
      ApiLogger.auth('AppState.login échoué → ${e.statusCode} ${e.message}');
      return e.message;
    } catch (e, st) {
      ApiLogger.error('POST', Uri.parse('${ApiConfig.apiBase}/auth/login'), e, st);
      return 'Connexion impossible. Vérifiez le réseau.';
    }
  }

  /// Demande un code OTP par SMS pour réinitialiser le mot de passe.
  Future<String?> requestPasswordReset({required String phone}) async {
    try {
      await _repository.requestPasswordReset(phone: phone);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Envoi du SMS impossible. Vérifiez le réseau.';
    }
  }

  /// Confirme le reset avec le code OTP et le nouveau mot de passe.
  Future<String?> confirmPasswordReset({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    try {
      await _repository.confirmPasswordReset(
        phone: phone,
        code: code,
        newPassword: newPassword,
      );
      return null;
    } on ApiException catch (e) {
      if (e.statusCode == 400) {
        return 'Code invalide ou expiré.';
      }
      return e.message;
    } catch (_) {
      return 'Réinitialisation impossible. Vérifiez le réseau.';
    }
  }

  /// Parcourir l'annuaire sans compte (déconnexion si session active).
  Future<void> enterAsGuest() async {
    await _repository.logout();
    settings = settings.copyWith(isLoggedIn: false);
    clientProfile = null;
    artisanProfile = null;
    favoriteIds = {};
    favoriteArtisansList = [];
    notifications = [];
    await refresh();
  }

  Future<String?> updateProfile(UserProfile profile) async {
    try {
      final updated = await _repository.updateProfile(profile);
      if (updated.isArtisan) {
        artisanProfile = updated;
      }
      clientProfile = updated;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Mise à jour impossible. Réessayez.';
    }
  }

  Future<void> updateSettings(AppSettings newSettings) async {
    settings = newSettings;
    await _repository.saveSettings(newSettings);
    notifyListeners();
  }

  Future<void> logout() async {
    await _repository.logout();
    settings = settings.copyWith(isLoggedIn: false);
    favoriteIds = {};
    favoriteArtisansList = [];
    notifications = [];
    clientProfile = null;
    artisanProfile = null;
    notifyListeners();
    await refresh();
  }

  Future<void> markNotificationRead(int id) async {
    final index = notifications.indexWhere((n) => n.id == id);
    if (index < 0 || notifications[index].isRead) return;

    await _repository.markNotificationRead(id);
    notifications = [
      for (var i = 0; i < notifications.length; i++)
        if (i == index)
          notifications[i].copyWith(isRead: true)
        else
          notifications[i],
    ];
    notifyListeners();
  }

  Future<void> markAllNotificationsRead() async {
    if (unreadNotificationCount == 0) return;

    await _repository.markAllNotificationsRead();
    notifications = [
      for (final n in notifications) n.copyWith(isRead: true),
    ];
    notifyListeners();
  }
}
