import 'dart:developer' as developer;

/// Logs réseau visibles dans `flutter run` / DevTools (filtre: [FasoTuuma]).
abstract final class ApiLogger {
  ApiLogger._();

  static const _tag = 'FasoTuuma';

  static void info(String message) {
    developer.log(message, name: _tag, level: 800);
  }

  static void request(String method, Uri uri, {Object? body, bool auth = true}) {
    final bodyPreview = _preview(body);
    info('→ $method $uri auth=$auth${bodyPreview.isEmpty ? '' : ' body=$bodyPreview'}');
  }

  static void response(String method, Uri uri, int status, {int? ms, String? body}) {
    final duration = ms != null ? ' ${ms}ms' : '';
    final preview = body != null && body.isNotEmpty ? ' ${_truncate(body)}' : '';
    info('← $method $uri → $status$duration$preview');
  }

  static void error(String method, Uri uri, Object error, [StackTrace? stack]) {
    developer.log(
      '✗ $method $uri → $error',
      name: _tag,
      level: 1000,
      error: error,
      stackTrace: stack,
    );
  }

  static void auth(String message) => info('[Auth] $message');

  static String _preview(Object? body) {
    if (body == null) return '';
    final text = body.toString();
    if (text.contains('password')) {
      return '{...}'; // ne jamais logger le mot de passe
    }
    return _truncate(text);
  }

  static String _truncate(String value, [int max = 280]) {
    if (value.length <= max) return value;
    return '${value.substring(0, max)}…';
  }
}
