import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'intent_catalog.dart';

enum AiLoadPhase {
  idle,
  initRuntime,
  preparingIntents,
  ready,
  fallback,
  error,
}

/// Recherche d'intention vocale 100 % locale (sans Rust / sans ONNX).
class VoiceIntentService extends ChangeNotifier {
  VoiceIntentService._();
  static final VoiceIntentService instance = VoiceIntentService._();

  final Map<String, Set<String>> _intentTokens = {};

  AiLoadPhase _phase = AiLoadPhase.idle;
  double _loadProgress = 0;
  String _statusLabel = '';
  String? _loadError;
  bool _loading = false;

  AiLoadPhase get phase => _phase;
  double get loadProgress => _loadProgress;
  String get statusLabel => _statusLabel;
  String? get loadError => _loadError;
  String? get currentFile => null;

  bool get isLoading => _loading;
  bool get isReady => _phase == AiLoadPhase.ready || _phase == AiLoadPhase.fallback;
  bool get usesEmbeddings => false;

  Future<void> init({bool force = false}) async {
    if (_loading) return;
    if (isReady && !force) return;

    _loading = true;
    _loadError = null;

    try {
      _update(AiLoadPhase.initRuntime, 0.15, 'Initialisation du moteur vocal…');
      await Future<void>.delayed(const Duration(milliseconds: 350));

      _update(AiLoadPhase.preparingIntents, 0.55, 'Indexation des catégories…');
      _buildIntentIndex();
      await Future<void>.delayed(const Duration(milliseconds: 400));

      _update(AiLoadPhase.ready, 1, 'Recherche vocale prête');
      _loading = false;
      notifyListeners();
    } catch (e) {
      _loadError = e.toString();
      _phase = AiLoadPhase.error;
      _statusLabel = 'Échec de l\'initialisation';
      _loading = false;
      notifyListeners();
    }
  }

  void skipToFallback() {
    if (isReady) return;
    _buildIntentIndex();
    _finishFallback('Mode recherche locale');
  }

  void _finishFallback(String label) {
    _phase = AiLoadPhase.fallback;
    _loadProgress = 1;
    _statusLabel = label;
    _loading = false;
    notifyListeners();
  }

  void _buildIntentIndex() {
    _intentTokens.clear();
    for (final intent in IntentCatalog.intents) {
      final tokens = <String>{};
      for (final phrase in intent.phrases) {
        tokens.addAll(_tokensFrom(phrase));
      }
      tokens.addAll(intent.keywords.map(_normalize));
      _intentTokens[intent.id] = tokens;
    }
  }

  void _update(AiLoadPhase phase, double progress, String label) {
    _phase = phase;
    _loadProgress = progress.clamp(0, 1);
    _statusLabel = label;
    notifyListeners();
  }

  VoiceIntentMatch? match(String rawText, {double threshold = 0.35}) {
    if (!isReady) return null;

    final text = rawText.trim();
    if (text.isEmpty) return null;

    final spokenTokens = _tokensFrom(text);
    if (spokenTokens.isEmpty) return null;

    String? bestId;
    String? bestLabel;
    var bestScore = 0.0;

    for (final intent in IntentCatalog.intents) {
      final reference = _intentTokens[intent.id];
      if (reference == null || reference.isEmpty) continue;

      final score = _overlapScore(spokenTokens, reference);
      if (score > bestScore) {
        bestScore = score;
        bestId = intent.id;
        bestLabel = intent.label;
      }
    }

    if (bestId == null || bestScore < threshold) return null;

    return VoiceIntentMatch(
      intentId: bestId,
      label: bestLabel!,
      score: bestScore,
      sourceText: text,
      usedEmbeddings: false,
    );
  }

  double _overlapScore(Set<String> spoken, Set<String> reference) {
    if (spoken.isEmpty || reference.isEmpty) return 0;

    var hits = 0;
    for (final token in spoken) {
      if (reference.contains(token)) hits++;
      for (final ref in reference) {
        if (ref.contains(token) || token.contains(ref)) {
          hits++;
          break;
        }
      }
    }

    final union = spoken.length + reference.length - hits;
    if (union <= 0) return 0;
    return hits / union;
  }

  Set<String> _tokensFrom(String text) {
    return _normalize(text)
        .split(RegExp(r'[^a-z0-9]+'))
        .where((t) => t.length >= 3)
        .toSet();
  }

  String _normalize(String value) {
    return value
        .toLowerCase()
        .replaceAll('é', 'e')
        .replaceAll('è', 'e')
        .replaceAll('ê', 'e')
        .replaceAll('à', 'a')
        .replaceAll('ù', 'u')
        .replaceAll('ô', 'o')
        .replaceAll('î', 'i')
        .replaceAll('ç', 'c');
  }

  static double cosineSimilarity(List<double> a, List<double> b) {
    if (a.length != b.length || a.isEmpty) return 0;

    var dot = 0.0;
    var normA = 0.0;
    var normB = 0.0;
    for (var i = 0; i < a.length; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    if (normA == 0 || normB == 0) return 0;
    return dot / (math.sqrt(normA) * math.sqrt(normB));
  }
}
