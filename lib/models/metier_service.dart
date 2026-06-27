class MetierService {
  const MetierService({
    required this.id,
    required this.name,
    this.description = '',
    this.priceMin,
    this.priceMax,
    this.ratingAvg = 0,
    this.ratingCount = 0,
    this.active = true,
  });

  final int id;
  final String name;
  final String description;
  final double? priceMin;
  final double? priceMax;
  final double ratingAvg;
  final int ratingCount;
  final bool active;

  factory MetierService.fromJson(Map<String, dynamic> json) => MetierService(
        id: (json['id'] as num).toInt(),
        name: json['name'] as String? ?? 'Prestation',
        description: json['description'] as String? ?? '',
        priceMin: (json['priceMin'] as num?)?.toDouble(),
        priceMax: (json['priceMax'] as num?)?.toDouble(),
        ratingAvg: (json['ratingAvg'] as num?)?.toDouble() ?? 0,
        ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
        active: json['active'] != false,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'description': description,
        'price_min': priceMin,
        'price_max': priceMax,
        'rating_avg': ratingAvg,
        'rating_count': ratingCount,
        'active': active ? 1 : 0,
      };

  factory MetierService.fromMap(Map<String, Object?> map) => MetierService(
        id: map['id'] as int,
        name: map['name'] as String,
        description: map['description'] as String? ?? '',
        priceMin: (map['price_min'] as num?)?.toDouble(),
        priceMax: (map['price_max'] as num?)?.toDouble(),
        ratingAvg: (map['rating_avg'] as num?)?.toDouble() ?? 0,
        ratingCount: (map['rating_count'] as num?)?.toInt() ?? 0,
        active: (map['active'] as int?) != 0,
      );
}
