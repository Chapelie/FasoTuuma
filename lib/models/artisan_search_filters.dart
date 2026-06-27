/// Filtres de recherche sur l'accueil (note minimale, proximité).
class ArtisanSearchFilters {
  const ArtisanSearchFilters({
    this.minRating = 0,
    this.proximityEnabled = false,
    this.radiusKm = 5,
  });

  /// 0 = toutes les notes ; sinon note minimale (ex. 4.0).
  final double minRating;

  /// Active le tri/filtre par distance GPS + rayon.
  final bool proximityEnabled;

  /// Rayon en km lorsque [proximityEnabled] est vrai.
  final double radiusKm;

  static const none = ArtisanSearchFilters();

  bool get isActive =>
      minRating > 0 || (proximityEnabled && radiusKm > 0);

  int get activeCount {
    var n = 0;
    if (minRating > 0) n++;
    if (proximityEnabled && radiusKm > 0) n++;
    return n;
  }

  ArtisanSearchFilters copyWith({
    double? minRating,
    bool? proximityEnabled,
    double? radiusKm,
  }) =>
      ArtisanSearchFilters(
        minRating: minRating ?? this.minRating,
        proximityEnabled: proximityEnabled ?? this.proximityEnabled,
        radiusKm: radiusKm ?? this.radiusKm,
      );
}
