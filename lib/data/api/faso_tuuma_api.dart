import 'dart:io';

import '../../core/config/api_config.dart';
import '../../core/logging/api_logger.dart';
import '../../models/app_category.dart';
import '../../models/app_notification.dart';
import '../../models/artisan.dart';
import '../../models/business.dart';
import '../../models/user_profile.dart';
import '../../models/user_review.dart';
import '../mappers/metier_mapper.dart';
import '../mappers/rating_mapper.dart';
import 'api_client.dart';
import 'auth_storage.dart';

/// Session utilisateur après login.
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.refreshToken,
    required this.user,
  });

  final String accessToken;
  final String refreshToken;
  final UserProfile user;
}

/// Client API Faso Tuuma — endpoints publics et authentifiés.
class FasoTuumaApi {
  FasoTuumaApi({ApiClient? client, AuthStorage? authStorage})
      : _client = client ?? ApiClient.instance,
        _authStorage = authStorage ?? AuthStorage.instance;

  static final FasoTuumaApi instance = FasoTuumaApi();

  final ApiClient _client;
  final AuthStorage _authStorage;

  UserProfile? _currentUser;

  UserProfile? get currentUser => _currentUser;

  Future<bool> get isAuthenticated async => _authStorage.hasSession;

  Future<void> restoreSession() async {
    ApiLogger.auth('Restauration session — base=${ApiConfig.apiBase}');
    if (!await _authStorage.hasSession) {
      ApiLogger.auth('Aucune session enregistrée');
      _currentUser = null;
      return;
    }
    final userJson = await _authStorage.userJson;
    if (userJson != null) {
      _currentUser = _userFromJson(userJson);
      ApiLogger.auth('Session restaurée : userId=${_currentUser?.id}');
    } else {
      ApiLogger.auth('Tokens présents mais profil absent');
    }
  }

  // ------------------------------------------------------------------ Auth

  Future<AuthSession> login({
    required String phone,
    required String password,
  }) async {
    final normalizedPhone = phone.trim();
    ApiLogger.auth('Login → phone=$normalizedPhone');
    try {
      final json = await _client.post(
        '/auth/login',
        body: {'phone': normalizedPhone, 'password': password},
        auth: false,
      ) as Map<String, dynamic>;

      final session = await _persistAuth(json);
      ApiLogger.auth('Login OK → userId=${session.user.id}');
      return session;
    } on ApiException catch (e) {
      ApiLogger.auth('Login échoué → ${e.statusCode} ${e.message}');
      rethrow;
    }
  }

  Future<AuthSession> register({
    required String firstname,
    required String lastname,
    required String phone,
    required String password,
    String email = '',
    String role = 'CLIENT',
  }) async {
    ApiLogger.auth('Register → phone=${phone.trim()} email=${email.trim()}');
    try {
      final json = await _client.post(
        '/auth/register',
        body: {
          'firstname': firstname.trim(),
          'lastname': lastname.trim(),
          'phone': phone.trim(),
          if (email.trim().isNotEmpty) 'email': email.trim(),
          'password': password,
          'role': role,
        },
        auth: false,
      ) as Map<String, dynamic>;

      final session = await _persistAuth(json);
      ApiLogger.auth('Register OK → userId=${session.user.id}');
      return session;
    } on ApiException catch (e) {
      ApiLogger.auth('Register échoué → ${e.statusCode} ${e.message}');
      rethrow;
    }
  }

  Future<void> logout() async {
    ApiLogger.auth('Logout');
    final refresh = await _authStorage.refreshToken;
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await _client.post(
          '/auth/logout',
          body: {'refreshToken': refresh},
          auth: false,
        );
        ApiLogger.auth('Logout serveur OK');
      } catch (e) {
        ApiLogger.auth('Logout serveur ignoré : $e');
      }
    }
    await _authStorage.clear();
    _currentUser = null;
  }

  Future<void> requestPasswordReset({required String phone}) async {
    ApiLogger.auth('Reset OTP request → phone=${phone.trim()}');
    await _client.post(
      '/auth/password/reset/request',
      body: {'phone': phone.trim()},
      auth: false,
    );
  }

  Future<void> confirmPasswordReset({
    required String phone,
    required String code,
    required String newPassword,
  }) async {
    ApiLogger.auth('Reset OTP confirm → phone=${phone.trim()}');
    await _client.post(
      '/auth/password/reset/confirm',
      body: {
        'phone': phone.trim(),
        'code': code.trim(),
        'newPassword': newPassword,
      },
      auth: false,
    );
  }

  Future<AuthSession> _persistAuth(Map<String, dynamic> json) async {
    final access = json['accessToken'] as String;
    final refresh = json['refreshToken'] as String;
    final userMap = json['user'] as Map<String, dynamic>;
    await _authStorage.saveTokens(
      accessToken: access,
      refreshToken: refresh,
    );
    await _authStorage.saveUser(userMap);
    final user = _userFromJson(userMap);
    _currentUser = user;
    return AuthSession(
      accessToken: access,
      refreshToken: refresh,
      user: user,
    );
  }

  UserProfile _userFromJson(Map<String, dynamic> json) {
    final roles = json['roles'];
    final isArtisan = roles is Iterable &&
        roles.map((e) => e.toString()).contains('ARTISAN');
    final first = json['firstname'] as String? ?? '';
    final last = json['lastname'] as String? ?? '';
    return UserProfile(
      id: (json['id'] as num).toInt(),
      firstname: first,
      lastname: last,
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      location: json['city'] as String? ?? 'Ouagadougou',
      photoUrl: '',
      isArtisan: isArtisan,
    );
  }

  Future<UserProfile> fetchCurrentUser() async {
    final json = await _client.get('/users/me') as Map<String, dynamic>;
    final user = _userFromJson(json);
    _currentUser = user;
    await _authStorage.saveUser(json);
    return user;
  }

  Future<UserProfile> updateProfile({
    required String firstname,
    required String lastname,
    String email = '',
    String city = '',
  }) async {
    final json = await _client.put(
      '/users/me',
      body: {
        'firstname': firstname.trim(),
        'lastname': lastname.trim(),
        if (email.trim().isNotEmpty) 'email': email.trim(),
        if (city.trim().isNotEmpty) 'city': city.trim(),
      },
    ) as Map<String, dynamic>;
    final user = _userFromJson(json);
    _currentUser = user;
    await _authStorage.saveUser(json);
    return user;
  }

  // ------------------------------------------------------------------ Public

  Future<List<Artisan>> searchMetiers({
    String query = '',
    String? categorySlug,
    double? lat,
    double? lng,
    double? radiusKm,
  }) async {
    final queryParams = <String, String>{
      'page': '0',
      'size': '${ApiConfig.defaultPageSize}',
    };
    if (query.trim().isNotEmpty) queryParams['q'] = query.trim();
    if (categorySlug != null) queryParams['categorySlug'] = categorySlug;
    if (lat != null) queryParams['lat'] = lat.toString();
    if (lng != null) queryParams['lng'] = lng.toString();
    if (radiusKm != null) queryParams['radiusKm'] = radiusKm.toString();

    final json = await _client.get('/search', query: queryParams, auth: false);
    return MetierMapper.pageContent(json)
        .map(MetierMapper.summaryToArtisan)
        .toList();
  }

  Future<List<Artisan>> listMetiers({
    double? lat,
    double? lng,
    double? radiusKm,
  }) =>
      searchMetiers(lat: lat, lng: lng, radiusKm: radiusKm);

  Future<Artisan?> getMetierDetail(int id) async {
    final json = await _client.get('/metiers/$id', auth: false);
    if (json is! Map<String, dynamic>) return null;
    return MetierMapper.detailToArtisan(json);
  }

  Future<List<Map<String, dynamic>>> listCategories() async {
    final json = await _client.get('/categories', auth: false);
    if (json is! List) return [];
    return json.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<AppCategory>> getCategories() async {
    final raw = await listCategories();
    return raw.map(AppCategory.fromJson).toList();
  }

  Future<List<Artisan>> semanticSearch({
    String query = '',
    String? categorySlug,
    double? lat,
    double? lng,
  }) async {
    final queryParams = <String, String>{
      'page': '0',
      'size': '${ApiConfig.defaultPageSize}',
    };
    if (query.trim().isNotEmpty) queryParams['q'] = query.trim();
    if (categorySlug != null) queryParams['categorySlug'] = categorySlug;
    if (lat != null) queryParams['lat'] = lat.toString();
    if (lng != null) queryParams['lng'] = lng.toString();

    final json = await _client.get('/search/semantic', query: queryParams, auth: false);
    return MetierMapper.pageContent(json)
        .map(MetierMapper.summaryToArtisan)
        .toList();
  }

  Future<List<Map<String, dynamic>>> searchSuggest(String query) async {
    if (query.trim().isEmpty) return [];
    final json = await _client.get(
      '/search/suggest',
      query: {'q': query.trim(), 'limit': '10'},
      auth: false,
    );
    if (json is! List) return [];
    return json.whereType<Map<String, dynamic>>().toList();
  }

  // ------------------------------------------------------------------ Auth required

  Future<List<Artisan>> getFavoriteMetiers() async {
    if (!await _authStorage.hasSession) return [];
    final json = await _client.get(
      '/client/favorites',
      query: {'page': '0', 'size': '${ApiConfig.defaultPageSize}'},
    );
    return MetierMapper.pageContent(json)
        .map(MetierMapper.summaryToArtisan)
        .toList();
  }

  Future<Set<int>> getFavoriteIds() async {
    if (!await _authStorage.hasSession) return {};
    final json = await _client.get(
      '/client/favorites',
      query: {'page': '0', 'size': '${ApiConfig.defaultPageSize}'},
    );
    return MetierMapper.pageContent(json)
        .map((m) => (m['id'] as num?)?.toInt())
        .whereType<int>()
        .toSet();
  }

  Future<void> addFavorite(int metierId) async {
    await _client.post('/client/favorites/$metierId');
  }

  Future<void> removeFavorite(int metierId) async {
    await _client.delete('/client/favorites/$metierId');
  }

  Future<List<AppNotification>> getNotifications() async {
    if (!await _authStorage.hasSession) return [];
    final json = await _client.get(
      '/notifications',
      query: {'page': '0', 'size': '50'},
    );
    return MetierMapper.pageContent(json).map(_notificationFromJson).toList();
  }

  AppNotification _notificationFromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: (json['id'] as num?)?.toInt(),
      title: json['title'] as String? ?? '',
      body: json['body'] as String? ?? '',
      type: _mapNotificationType(json['type'] as String?),
      isRead: json['read'] == true,
      createdAt: MetierMapper.formatInstant(json['createdAt']),
    );
  }

  NotificationType _mapNotificationType(String? type) {
    switch (type) {
      case 'NEW_REVIEW':
        return NotificationType.review;
      case 'NEW_MESSAGE':
        return NotificationType.message;
      case 'ORDER_STATUS':
        return NotificationType.system;
      default:
        return NotificationType.system;
    }
  }

  Future<void> markNotificationRead(int id) async {
    await _client.patch('/notifications/$id/read');
  }

  Future<void> markAllNotificationsRead() async {
    await _client.patch('/notifications/read-all');
  }

  Future<List<Business>> listMyMetiers() async {
    if (!await _authStorage.hasSession) return [];
    final json = await _client.get(
      '/metiers/mine',
      query: {'page': '0', 'size': '${ApiConfig.defaultPageSize}'},
    );
    final summaries = MetierMapper.pageContent(json);
    if (summaries.isEmpty) return [];

    final businesses = await Future.wait(
      summaries.map((summary) async {
        final id = (summary['id'] as num).toInt();
        final detail = await _client.get('/metiers/$id');
        if (detail is Map<String, dynamic>) {
          return MetierMapper.detailToBusiness(detail);
        }
        return MetierMapper.summaryToBusiness(summary);
      }),
    );
    return businesses;
  }

  Future<void> publishMetier(int id) async {
    await _client.post('/metiers/$id/publish');
  }

  Future<void> unpublishMetier(int id) async {
    await _client.post('/metiers/$id/unpublish');
  }

  Future<Business> createMetier({
    required String name,
    required String description,
    required String location,
    required String phone,
    List<int>? categoryIds,
    int? coverFileId,
    double? lat,
    double? lng,
    String? sector,
    String? street,
    String? addressDescription,
    String city = 'Ouagadougou',
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'description': description.trim(),
      'address': {
        'city': city,
        'district': location.trim(),
        if (sector != null && sector.trim().isNotEmpty) 'sector': sector.trim(),
        if (street != null && street.trim().isNotEmpty) 'street': street.trim(),
      },
      if (addressDescription != null && addressDescription.trim().isNotEmpty)
        'addressDescription': addressDescription.trim(),
      if (lat != null) 'gpsLat': lat,
      if (lng != null) 'gpsLng': lng,
      if (categoryIds != null && categoryIds.isNotEmpty)
        'categoryIds': categoryIds,
      if (coverFileId != null) 'coverFileId': coverFileId,
    };
    final json = await _client.post('/metiers', body: body) as Map<String, dynamic>;
    final id = (json['id'] as num).toInt();
    if (phone.trim().isNotEmpty) {
      await _client.put('/metiers/$id/phones', body: [
        {'number': phone.trim(), 'whatsapp': true, 'label': 'Principal'},
      ]);
      final detail = await _client.get('/metiers/$id');
      if (detail is Map<String, dynamic>) {
        return MetierMapper.detailToBusiness(detail);
      }
    }
    return MetierMapper.detailToBusiness(json);
  }

  Future<int> uploadMedia(File file) async {
    final json =
        await _client.uploadMultipart('/media', file) as Map<String, dynamic>;
    return (json['id'] as num).toInt();
  }

  Future<void> addMetierGalleryItem(
    int metierId,
    int fileId, {
    int position = 0,
  }) async {
    await _client.post(
      '/metiers/$metierId/gallery',
      body: {'fileId': fileId, 'position': position},
    );
  }

  Future<void> replaceMetierHours(
    int metierId,
    List<Map<String, dynamic>> hours,
  ) async {
    await _client.put('/metiers/$metierId/hours', body: hours);
  }

  Future<void> addMetierService(
    int metierId, {
    required String name,
    String? description,
    int? priceMin,
    int? priceMax,
  }) async {
    await _client.post(
      '/metiers/$metierId/services',
      body: {
        'name': name.trim(),
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
        if (priceMin != null) 'priceMin': priceMin,
        if (priceMax != null) 'priceMax': priceMax,
        'active': true,
      },
    );
  }

  Future<Business> updateMetier({
    required int id,
    required String name,
    required String description,
    required String location,
    required String phone,
    List<int>? categoryIds,
    double? lat,
    double? lng,
  }) async {
    final body = <String, dynamic>{
      'name': name.trim(),
      'description': description.trim(),
      'address': {'city': 'Ouagadougou', 'district': location.trim()},
      if (categoryIds != null && categoryIds.isNotEmpty)
        'categoryIds': categoryIds,
      if (lat != null) 'gpsLat': lat,
      if (lng != null) 'gpsLng': lng,
    };
    final json = await _client.put('/metiers/$id', body: body) as Map<String, dynamic>;
    if (phone.trim().isNotEmpty) {
      await _client.put('/metiers/$id/phones', body: [
        {'number': phone.trim(), 'whatsapp': true, 'label': 'Principal'},
      ]);
    }
    final detail = await _client.get('/metiers/$id');
    if (detail is Map<String, dynamic>) {
      return MetierMapper.detailToBusiness(detail);
    }
    return MetierMapper.detailToBusiness(json);
  }

  Future<List<UserReview>> getClientRatings() async {
    if (!await _authStorage.hasSession) return [];
    final json = await _client.get(
      '/client/ratings',
      query: {'page': '0', 'size': '50'},
    );
    return MetierMapper.pageContent(json)
        .map((m) => RatingMapper.clientRatingFromJson(m))
        .toList();
  }

  Future<List<Review>> getMetierRatings(int metierId) async {
    final json = await _client.get(
      '/metiers/$metierId/ratings',
      query: {'page': '0', 'size': '20'},
      auth: false,
    );
    return RatingMapper.publicReviewsFromPage(json);
  }

  Future<UserReview> submitMetierRating({
    required int metierId,
    required double rating,
    required String comment,
    String? metierName,
    String? category,
  }) async {
    final json = await _client.post(
      '/metiers/$metierId/ratings',
      body: {
        'rating': rating.round(),
        if (comment.isNotEmpty) 'comment': comment,
      },
    ) as Map<String, dynamic>;
    return RatingMapper.clientRatingFromJson(
      json,
      metierId: metierId,
      metierName: metierName,
      category: category,
    );
  }

  Future<bool> hasRatedMetier(int metierId) async {
    final reviews = await getClientRatings();
    return reviews.any((r) => r.artisanId == metierId);
  }

  @Deprecated('Use getMetierRatings')
  Future<List<Review>> getServiceRatings(int serviceId) async {
    final json = await _client.get(
      '/services/$serviceId/ratings',
      query: {'page': '0', 'size': '20'},
      auth: false,
    );
    return RatingMapper.publicReviewsFromPage(json);
  }

  @Deprecated('Use submitMetierRating')
  Future<UserReview> submitServiceRating({
    required int serviceId,
    required double rating,
    required String comment,
    int? metierId,
    String? metierName,
    String? category,
  }) async {
    final json = await _client.post(
      '/services/$serviceId/ratings',
      body: {
        'rating': rating.round(),
        if (comment.isNotEmpty) 'comment': comment,
      },
    ) as Map<String, dynamic>;
    return RatingMapper.clientRatingFromJson(
      json,
      metierId: metierId,
      metierName: metierName,
      category: category,
    );
  }

  Future<bool> hasRatedService(int serviceId) async {
    final reviews = await getClientRatings();
    return reviews.any((r) => r.serviceId == serviceId);
  }

  Future<int> getUnreadNotificationCount() async {
    if (!await _authStorage.hasSession) return 0;
    final json = await _client.get('/notifications/unread-count');
    if (json is Map && json['count'] != null) {
      return (json['count'] as num).toInt();
    }
    return 0;
  }

  Future<Map<String, dynamic>?> getClientSummary() async {
    if (!await _authStorage.hasSession) return null;
    final json = await _client.get('/client/summary');
    if (json is Map<String, dynamic>) return json;
    return null;
  }

  /// Active le rôle ARTISAN sur le compte connecté (idempotent).
  Future<AuthSession> becomeArtisan() async {
    ApiLogger.auth('Become artisan');
    try {
      final json = await _client.post('/account/become-artisan')
          as Map<String, dynamic>;
      final session = await _persistAuth(json);
      ApiLogger.auth('Become artisan OK → userId=${session.user.id}');
      return session;
    } on ApiException catch (e) {
      ApiLogger.auth('Become artisan échoué → ${e.statusCode} ${e.message}');
      rethrow;
    }
  }
}
