import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/artisan_search_filters.dart';
import '../../../widgets/ux_helpers.dart';

/// Bottom sheet : note minimale + proximité (rayon).
Future<ArtisanSearchFilters?> showSearchFiltersSheet(
  BuildContext context, {
  required ArtisanSearchFilters initial,
}) {
  return showModalBottomSheet<ArtisanSearchFilters>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _SearchFiltersSheet(initial: initial),
  );
}

class _SearchFiltersSheet extends StatefulWidget {
  const _SearchFiltersSheet({required this.initial});

  final ArtisanSearchFilters initial;

  @override
  State<_SearchFiltersSheet> createState() => _SearchFiltersSheetState();
}

class _SearchFiltersSheetState extends State<_SearchFiltersSheet> {
  late double _minRating;
  late bool _proximity;
  late double _radiusKm;

  static const _ratingOptions = [
    (0.0, 'Toutes'),
    (3.0, '3+ étoiles'),
    (4.0, '4+ étoiles'),
    (4.5, '4,5+ étoiles'),
  ];

  static const _radiusOptions = [2.0, 5.0, 10.0, 20.0];

  @override
  void initState() {
    super.initState();
    _minRating = widget.initial.minRating;
    _proximity = widget.initial.proximityEnabled;
    _radiusKm = widget.initial.radiusKm;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        width * 0.05,
        width * 0.04,
        width * 0.05,
        bottom + width * 0.05,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          SizedBox(height: width * 0.04),
          Text(
            'Filtres',
            style: TextStyle(
              fontSize: width * 0.048,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: width * 0.045),
          Text(
            'Note minimale',
            style: TextStyle(
              fontSize: width * 0.036,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: width * 0.025),
          Wrap(
            spacing: width * 0.02,
            runSpacing: width * 0.02,
            children: _ratingOptions.map((opt) {
              final selected = _minRating == opt.$1;
              return ChoiceChip(
                label: Text(opt.$2),
                selected: selected,
                onSelected: (_) => setState(() => _minRating = opt.$1),
                selectedColor: AppColors.lightGreen,
                labelStyle: TextStyle(
                  color: selected
                      ? AppColors.primaryGreen
                      : AppColors.textSecondary,
                  fontWeight:
                      selected ? FontWeight.w700 : FontWeight.w500,
                ),
                side: BorderSide(
                  color: selected
                      ? AppColors.primaryGreen
                      : AppColors.borderLight,
                ),
              );
            }).toList(),
          ),
          SizedBox(height: width * 0.045),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Proximité',
              style: TextStyle(
                fontSize: width * 0.036,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              'Commerces dans un rayon autour de vous',
              style: TextStyle(
                fontSize: width * 0.03,
                color: AppColors.textSecondary,
              ),
            ),
            value: _proximity,
            activeThumbColor: AppColors.primaryGreen,
            onChanged: (v) => setState(() => _proximity = v),
          ),
          if (_proximity) ...[
            SizedBox(height: width * 0.02),
            Wrap(
              spacing: width * 0.02,
              runSpacing: width * 0.02,
              children: _radiusOptions.map((km) {
                final selected = _radiusKm == km;
                return ChoiceChip(
                  avatar: Icon(
                    Iconsax.gps,
                    size: 16,
                    color: selected
                        ? AppColors.primaryGreen
                        : AppColors.textMuted,
                  ),
                  label: Text('${km.toInt()} km'),
                  selected: selected,
                  onSelected: (_) => setState(() => _radiusKm = km),
                  selectedColor: AppColors.lightGreen,
                  labelStyle: TextStyle(
                    color: selected
                        ? AppColors.primaryGreen
                        : AppColors.textSecondary,
                    fontWeight:
                        selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                );
              }).toList(),
            ),
          ],
          SizedBox(height: width * 0.055),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    AppHaptics.light();
                    Navigator.pop(context, ArtisanSearchFilters.none);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondary,
                    side: const BorderSide(color: AppColors.borderLight),
                    padding: EdgeInsets.symmetric(vertical: width * 0.032),
                  ),
                  child: const Text('Réinitialiser'),
                ),
              ),
              SizedBox(width: width * 0.03),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: () {
                    AppHaptics.light();
                    Navigator.pop(
                      context,
                      ArtisanSearchFilters(
                        minRating: _minRating,
                        proximityEnabled: _proximity,
                        radiusKm: _radiusKm,
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    padding: EdgeInsets.symmetric(vertical: width * 0.032),
                  ),
                  child: const Text('Appliquer'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
