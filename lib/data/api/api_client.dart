import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

import '../../core/config/api_config.dart';
import '../../core/utils/image_upload_utils.dart';
import '../../core/logging/api_logger.dart';
import 'auth_storage.dart';

class ApiException implements Exception {
  ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Client HTTP bas niveau — ajoute le Bearer JWT si disponible.
class ApiClient {
  ApiClient({AuthStorage? authStorage, http.Client? httpClient})
      : _authStorage = authStorage ?? AuthStorage.instance,
        _http = httpClient ?? http.Client();

  static final ApiClient instance = ApiClient();

  final AuthStorage _authStorage;
  final http.Client _http;

  Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (auth) {
      final token = await _authStorage.accessToken;
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final normalized = path.startsWith('/') ? path : '/$path';
    return Uri.parse('${ApiConfig.apiBase}$normalized')
        .replace(queryParameters: query?.isEmpty ?? true ? null : query);
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    bool auth = true,
  }) async {
    final uri = _uri(path);
    ApiLogger.request('PUT', uri, body: body, auth: auth);
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _send(
        () async => _http.put(
          uri,
          headers: await _headers(auth: auth),
          body: body == null ? null : jsonEncode(body),
        ),
        auth: auth,
      );
      stopwatch.stop();
      ApiLogger.response('PUT', uri, response.statusCode, ms: stopwatch.elapsedMilliseconds, body: response.body);
      return _decode(response, auth: auth, retry: () => put(path, body: body, auth: auth));
    } on TimeoutException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('PUT', uri, 'Timeout', st);
      throw ApiException(0, 'Délai dépassé — le serveur ne répond pas.');
    } on SocketException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('PUT', uri, e, st);
      throw ApiException(0, 'Réseau indisponible : ${e.message}');
    } on ApiException {
      rethrow;
    } catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('PUT', uri, e, st);
      throw ApiException(0, 'Erreur réseau : $e');
    }
  }

  Future<http.Response> _send(
    Future<http.Response> Function() request, {
    required bool auth,
    bool retried = false,
  }) async {
    final response = await request().timeout(ApiConfig.receiveTimeout);
    if (response.statusCode == 401 && auth && !retried) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        return _send(request, auth: auth, retried: true);
      }
    }
    return response;
  }

  Future<bool> _tryRefreshToken() async {
    final refresh = await _authStorage.refreshToken;
    if (refresh == null || refresh.isEmpty) return false;
    try {
      final uri = _uri('/auth/refresh');
      ApiLogger.auth('Refresh token');
      final response = await _http
          .post(
            uri,
            headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
            body: jsonEncode({'refreshToken': refresh}),
          )
          .timeout(ApiConfig.receiveTimeout);
      if (response.statusCode != 200) return false;
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      await _authStorage.saveTokens(
        accessToken: json['accessToken'] as String,
        refreshToken: json['refreshToken'] as String,
      );
      ApiLogger.auth('Refresh token OK');
      return true;
    } catch (e) {
      ApiLogger.auth('Refresh token échoué : $e');
      return false;
    }
  }

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    bool auth = true,
  }) async {
    final uri = _uri(path, query);
    ApiLogger.request('GET', uri, auth: auth);
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _send(
        () async => _http.get(uri, headers: await _headers(auth: auth)),
        auth: auth,
      );
      stopwatch.stop();
      ApiLogger.response('GET', uri, response.statusCode, ms: stopwatch.elapsedMilliseconds, body: response.body);
      return _decode(response, auth: auth, retry: () => get(path, query: query, auth: auth));
    } on TimeoutException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('GET', uri, 'Timeout après ${stopwatch.elapsedMilliseconds}ms', st);
      throw ApiException(0, 'Délai dépassé — le serveur ne répond pas.');
    } on SocketException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('GET', uri, e, st);
      throw ApiException(0, 'Réseau indisponible : ${e.message}');
    } on ApiException {
      rethrow;
    } catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('GET', uri, e, st);
      throw ApiException(0, 'Erreur réseau : $e');
    }
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    bool auth = true,
  }) async {
    final uri = _uri(path);
    ApiLogger.request('POST', uri, body: body, auth: auth);
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _send(
        () async => _http.post(
          uri,
          headers: await _headers(auth: auth),
          body: body == null ? null : jsonEncode(body),
        ),
        auth: auth,
      );
      stopwatch.stop();
      ApiLogger.response('POST', uri, response.statusCode, ms: stopwatch.elapsedMilliseconds, body: response.body);
      return _decode(response, auth: auth, retry: () => post(path, body: body, auth: auth));
    } on TimeoutException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('POST', uri, 'Timeout après ${stopwatch.elapsedMilliseconds}ms', st);
      throw ApiException(0, 'Délai dépassé — le serveur ne répond pas.');
    } on SocketException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('POST', uri, e, st);
      throw ApiException(0, 'Réseau indisponible : ${e.message}');
    } on ApiException {
      rethrow;
    } catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('POST', uri, e, st);
      throw ApiException(0, 'Erreur réseau : $e');
    }
  }

  Future<dynamic> patch(String path, {bool auth = true}) async {
    final uri = _uri(path);
    ApiLogger.request('PATCH', uri, auth: auth);
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _send(
        () async => _http.patch(uri, headers: await _headers(auth: auth)),
        auth: auth,
      );
      stopwatch.stop();
      ApiLogger.response('PATCH', uri, response.statusCode, ms: stopwatch.elapsedMilliseconds, body: response.body);
      return _decode(response, auth: auth, retry: () => patch(path, auth: auth));
    } on TimeoutException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('PATCH', uri, 'Timeout', st);
      throw ApiException(0, 'Délai dépassé — le serveur ne répond pas.');
    } on SocketException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('PATCH', uri, e, st);
      throw ApiException(0, 'Réseau indisponible : ${e.message}');
    } on ApiException {
      rethrow;
    } catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('PATCH', uri, e, st);
      throw ApiException(0, 'Erreur réseau : $e');
    }
  }

  Future<dynamic> uploadMultipart(
    String path,
    File file, {
    bool auth = true,
  }) async {
    final uri = _uri(path);
    ApiLogger.request('POST (multipart)', uri, auth: auth);
    final stopwatch = Stopwatch()..start();
    try {
      Future<http.StreamedResponse> sendRequest() async {
        final request = http.MultipartRequest('POST', uri);
        request.headers['Accept'] = 'application/json';
        if (auth) {
          final token = await _authStorage.accessToken;
          if (token != null && token.isNotEmpty) {
            request.headers['Authorization'] = 'Bearer $token';
          }
        }
        request.files.add(
          await http.MultipartFile.fromPath(
            'file',
            file.path,
            contentType: MediaType.parse(ImageUploadUtils.mimeTypeFor(file)),
          ),
        );
        return _http.send(request).timeout(ApiConfig.receiveTimeout);
      }

      var streamed = await sendRequest();
      if (streamed.statusCode == 401 && auth) {
        final refreshed = await _tryRefreshToken();
        if (refreshed) streamed = await sendRequest();
      }
      final response = await http.Response.fromStream(streamed);
      stopwatch.stop();
      ApiLogger.response(
        'POST',
        uri,
        response.statusCode,
        ms: stopwatch.elapsedMilliseconds,
        body: response.body,
      );
      return _decode(
        response,
        auth: auth,
        retry: () => uploadMultipart(path, file, auth: auth),
      );
    } on TimeoutException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('POST (multipart)', uri, 'Timeout', st);
      throw ApiException(0, 'Délai dépassé — le serveur ne répond pas.');
    } on SocketException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('POST (multipart)', uri, e, st);
      throw ApiException(0, 'Réseau indisponible : ${e.message}');
    } on ApiException {
      rethrow;
    } catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('POST (multipart)', uri, e, st);
      throw ApiException(0, 'Erreur réseau : $e');
    }
  }

  Future<void> delete(String path, {bool auth = true}) async {
    final uri = _uri(path);
    ApiLogger.request('DELETE', uri, auth: auth);
    final stopwatch = Stopwatch()..start();
    try {
      final response = await _send(
        () async => _http.delete(uri, headers: await _headers(auth: auth)),
        auth: auth,
      );
      stopwatch.stop();
      ApiLogger.response('DELETE', uri, response.statusCode, ms: stopwatch.elapsedMilliseconds, body: response.body);
      if (response.statusCode >= 400) {
        if (response.statusCode == 401 && auth) {
          final retried = await _tryRefreshToken();
          if (retried) return delete(path, auth: auth);
        }
        throw _exceptionFromResponse(response);
      }
    } on TimeoutException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('DELETE', uri, 'Timeout', st);
      throw ApiException(0, 'Délai dépassé — le serveur ne répond pas.');
    } on SocketException catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('DELETE', uri, e, st);
      throw ApiException(0, 'Réseau indisponible : ${e.message}');
    } on ApiException {
      rethrow;
    } catch (e, st) {
      stopwatch.stop();
      ApiLogger.error('DELETE', uri, e, st);
      throw ApiException(0, 'Erreur réseau : $e');
    }
  }

  dynamic _decode(
    http.Response response, {
    bool auth = false,
    Future<dynamic> Function()? retry,
  }) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }
    if (response.statusCode == 401 && auth && retry != null) {
      throw ApiException(401, 'Session expirée.');
    }
    throw _exceptionFromResponse(response);
  }

  ApiException _exceptionFromResponse(http.Response response) {
    final message = _parseErrorMessage(response.statusCode, response.body);
    return ApiException(response.statusCode, message);
  }

  String _parseErrorMessage(int statusCode, String body) {
    if (body.isEmpty) return _defaultMessage(statusCode);

    try {
      final json = jsonDecode(body);
      if (json is Map) {
        final message = json['message'];
        if (message is String && message.isNotEmpty) {
          return _humanizeServerMessage(message, statusCode);
        }
        final error = json['error'];
        if (error is String && error.isNotEmpty) {
          return _humanizeServerMessage(error, statusCode);
        }
      }
    } catch (_) {}

    return _humanizeServerMessage(body, statusCode);
  }

  String _humanizeServerMessage(String raw, int statusCode) {
    if (statusCode == 401) {
      return 'Identifiants incorrects.';
    }
    if (statusCode == 405) {
      return 'Méthode refusée par le serveur (405). Vérifiez l\'URL de l\'API.';
    }
    if (statusCode == 301 || statusCode == 302) {
      return 'Redirection serveur — utilisez HTTPS.';
    }
    if (raw.contains('Required request body is missing')) {
      return 'Erreur serveur : corps de requête perdu (redirection HTTP→HTTPS ?).';
    }
    if (raw.length > 200) {
      return '${raw.substring(0, 200)}…';
    }
    return raw;
  }

  String _defaultMessage(int statusCode) {
    switch (statusCode) {
      case 401:
        return 'Identifiants incorrects.';
      case 403:
        return 'Accès refusé.';
      case 404:
        return 'Ressource introuvable sur le serveur.';
      case 409:
        return 'Conflit — cette ressource existe déjà.';
      case 500:
        return 'Erreur interne du serveur.';
      default:
        return 'Erreur serveur ($statusCode).';
    }
  }
}
