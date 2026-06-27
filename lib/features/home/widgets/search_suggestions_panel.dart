import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/search_suggestion.dart';

/// Panneau d'autocomplétion sous la barre de recherche.
class SearchSuggestionsPanel extends StatelessWidget {
  const SearchSuggestionsPanel({
    super.key,
    required this.suggestions,
    required this.onSelected,
  });

  final List<SearchSuggestion> suggestions;
  final ValueChanged<SearchSuggestion> onSelected;

  static const _maxVisibleItems = 5;

  IconData _iconFor(SearchSuggestion s) {
    if (s.isCategory) return Iconsax.category;
    if (s.type == 'SERVICE') return Iconsax.box;
    return Iconsax.shop;
  }

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();

    final width = MediaQuery.sizeOf(context).width;
    final visible = suggestions.take(_maxVisibleItems).toList(growable: false);

    return Material(
      elevation: 8,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
      color: AppColors.white,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: width * 0.55),
        child: ListView.separated(
          shrinkWrap: true,
          physics: const ClampingScrollPhysics(),
          padding: EdgeInsets.symmetric(vertical: width * 0.015),
          itemCount: visible.length,
          separatorBuilder: (_, __) => Divider(
            height: 1,
            indent: width * 0.14,
            color: AppColors.lightGreen,
          ),
          itemBuilder: (context, index) {
            final item = visible[index];
            return ListTile(
              dense: true,
              leading: Icon(
                _iconFor(item),
                color: AppColors.primaryGreen,
                size: width * 0.048,
              ),
              title: Text(
                item.label,
                style: TextStyle(
                  fontSize: width * 0.034,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: item.isCategory
                  ? Text(
                      'Catégorie',
                      style: TextStyle(
                        fontSize: width * 0.028,
                        color: AppColors.textMuted,
                      ),
                    )
                  : null,
              onTap: () => onSelected(item),
            );
          },
        ),
      ),
    );
  }
}
