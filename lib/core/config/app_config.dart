import '../../core/config/api_config.dart';



/// Configuration globale — données serveur uniquement.

class AppConfig {

  AppConfig._();



  static bool isRemoteUrl(String url) {

    final trimmed = url.trim();

    return trimmed.startsWith('http://') || trimmed.startsWith('https://');

  }



  static bool isAssetPath(String url) {

    final trimmed = url.trim();

    return trimmed.startsWith('assets/');

  }



  /// URL utilisable pour affichage : assets locaux, chemins API ou URLs complètes.

  static String resolveImageUrl(String url) {

    final trimmed = url.trim();

    if (trimmed.isEmpty) return '';

    if (isAssetPath(trimmed)) return trimmed;

    if (trimmed.startsWith('/')) return '${ApiConfig.baseUrl}$trimmed';

    return trimmed;

  }

}

