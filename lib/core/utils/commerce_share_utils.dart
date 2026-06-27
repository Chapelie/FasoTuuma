import '../../core/config/api_config.dart';
import '../../models/artisan.dart';
import '../../models/business.dart';

/// Liens de partage d'un commerce (deep link app + carte).
abstract final class CommerceShareUtils {
  CommerceShareUtils._();

  /// Ouvre l'app sur la fiche / carte du commerce.
  static String deepLink(int metierId) => 'fasotuuma://commerce/$metierId';

  /// Lien web (fallback si l'app n'est pas installée).
  static String webLink(int metierId) =>
      '${ApiConfig.baseUrl}/commerce/$metierId';

  static String mapLink({required double lat, required double lng}) =>
      'https://www.google.com/maps/search/?api=1&query=$lat,$lng';

  static String messageFromArtisan(Artisan artisan) {
    final id = artisan.id;
    final lines = <String>[
      '${artisan.name} — ${artisan.category}',
      if (artisan.location.isNotEmpty) artisan.location,
      if (artisan.rating > 0 && artisan.reviewCount > 0)
        'Note : ${artisan.rating}/5 (${artisan.reviewCount} avis)',
    ];
    if (id != null) {
      lines.add('');
      lines.add('Voir sur Faso Tuuma :');
      lines.add(deepLink(id));
      lines.add('');
      lines.add('Carte :');
      lines.add(mapLink(lat: artisan.latitude, lng: artisan.longitude));
    }
    return lines.join('\n');
  }

  static String messageFromBusiness(Business business) {
    final id = business.id;
    final lines = <String>[
      business.name,
      if (business.category.isNotEmpty) business.category,
      if (business.location.isNotEmpty) business.location,
    ];
    if (id != null) {
      lines.add('');
      lines.add('Voir sur Faso Tuuma :');
      lines.add(deepLink(id));
      if (business.latitude != null && business.longitude != null) {
        lines.add('');
        lines.add('Carte :');
        lines.add(
          mapLink(lat: business.latitude!, lng: business.longitude!),
        );
      }
    }
    return lines.join('\n');
  }
}
