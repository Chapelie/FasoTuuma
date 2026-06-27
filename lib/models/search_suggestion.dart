/// Suggestion d'autocomplétion (`GET /api/search/suggest`).
class SearchSuggestion {
  const SearchSuggestion({
    required this.type,
    required this.label,
    required this.value,
  });

  final String type;
  final String label;
  final String value;

  bool get isCategory => type == 'CATEGORY';

  factory SearchSuggestion.fromJson(Map<String, dynamic> json) =>
      SearchSuggestion(
        type: json['type'] as String? ?? '',
        label: json['label'] as String? ?? '',
        value: json['value'] as String? ?? '',
      );
}
