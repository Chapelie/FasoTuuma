/// Configuration de l'API Faso Tuuma (backend déployé).
abstract final class ApiConfig {
  ApiConfig._();

  /// HTTPS obligatoire : nginx redirige HTTP → HTTPS (301) et le corps POST est perdu.
  static const baseUrl = 'https://tuuma.openbangre.com';

  static const apiPrefix = '/api';

  static String get apiBase => '$baseUrl$apiPrefix';

  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 30);

  /// Taille de page par défaut pour les listes paginées Spring.
  static const defaultPageSize = 100;
}
