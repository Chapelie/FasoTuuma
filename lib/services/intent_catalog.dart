/// Intention vocale reconnue localement via MiniLM + similarité cosinus.
class VoiceIntentDefinition {
  const VoiceIntentDefinition({
    required this.id,
    required this.label,
    required this.phrases,
    this.keywords = const [],
  });

  final String id;
  final String label;

  /// Phrases utilisées pour pré-calculer les embeddings MiniLM.
  final List<String> phrases;

  /// Mots-clés français en secours si le modèle n'est pas chargé.
  final List<String> keywords;
}

/// Catalogue d'intentions adapté à Faso Tuuma (artisans Ouagadougou).
class IntentCatalog {
  IntentCatalog._();

  static const intents = <VoiceIntentDefinition>[
    VoiceIntentDefinition(
      id: 'plombier',
      label: 'Trouver un plombier',
      phrases: [
        'trouver un plombier',
        'réparation fuite eau',
        'besoin d un plombier',
      ],
      keywords: ['plombier', 'plomberie', 'fuite', 'eau', 'tuyau'],
    ),
    VoiceIntentDefinition(
      id: 'electricien',
      label: 'Trouver un électricien',
      phrases: [
        'trouver un électricien',
        'panne électrique installation',
        'besoin d un électricien',
      ],
      keywords: ['électricien', 'electricien', 'électrique', 'courant', 'panne'],
    ),
    VoiceIntentDefinition(
      id: 'coiffeur',
      label: 'Trouver un coiffeur',
      phrases: [
        'trouver un coiffeur',
        'coupe de cheveux salon',
        'coiffure près de moi',
      ],
      keywords: ['coiffeur', 'coiffure', 'cheveux', 'salon'],
    ),
    VoiceIntentDefinition(
      id: 'mecanicien',
      label: 'Trouver un mécanicien',
      phrases: [
        'trouver un mécanicien',
        'réparation voiture moto garage',
        'panne moteur',
      ],
      keywords: ['mécanicien', 'mecanicien', 'garage', 'voiture', 'moto', 'moteur'],
    ),
    VoiceIntentDefinition(
      id: 'couturier',
      label: 'Trouver un couturier',
      phrases: [
        'trouver un couturier',
        'tailleur vêtements retouche',
        'coudre un habit',
      ],
      keywords: ['couturier', 'couture', 'tailleur', 'vêtement', 'retouche'],
    ),
    VoiceIntentDefinition(
      id: 'soudeur',
      label: 'Trouver un soudeur',
      phrases: [
        'trouver un soudeur',
        'soudure métal ferronnerie',
        'travail de soudure',
      ],
      keywords: ['soudeur', 'soudure', 'metal', 'fer'],
    ),
  ];

  static VoiceIntentDefinition? byId(String id) {
    for (final intent in intents) {
      if (intent.id == id) return intent;
    }
    return null;
  }

  static String? categoryForIntent(String intentId) {
    const map = {
      'plombier': 'Plombier',
      'electricien': 'Électricien',
      'coiffeur': 'Coiffeur',
      'mecanicien': 'Mécanicien',
      'couturier': 'Couturier',
      'soudeur': 'Soudeur',
    };
    return map[intentId];
  }

  /// Slug API (`categorySlug`) correspondant à une intention vocale.
  static String? slugForIntent(String intentId) {
    const map = {
      'plombier': 'plombier',
      'electricien': 'electricien-batiment',
      'coiffeur': 'coiffeur',
      'mecanicien': 'mecanicien-auto',
      'couturier': 'couturier',
      'soudeur': 'soudeur',
    };
    return map[intentId];
  }
}

class VoiceIntentMatch {
  const VoiceIntentMatch({
    required this.intentId,
    required this.label,
    required this.score,
    required this.sourceText,
    required this.usedEmbeddings,
  });

  final String intentId;
  final String label;
  final double score;
  final String sourceText;
  final bool usedEmbeddings;
}
