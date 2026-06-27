import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/app_category.dart';
import '../../../state/app_state.dart';

class CategorySelector extends StatefulWidget {
  const CategorySelector({super.key, this.onCategorySelected});

  final ValueChanged<AppCategory>? onCategorySelected;

  @override
  State<CategorySelector> createState() => _CategorySelectorState();
}

class _CategorySelectorState extends State<CategorySelector> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final rowHeight = width * 0.165;
    final itemWidth = width * 0.14;
    final labelFontSize = width * 0.023;
    final labelGap = width * 0.005;
    const labelLineHeight = 1.1;
    const maxLabelLines = 2;
    final labelBlockHeight =
        labelFontSize * labelLineHeight * maxLabelLines;
    final iconBox = (rowHeight - labelGap - labelBlockHeight)
        .clamp(24.0, itemWidth * 0.72)
        .toDouble();
    final categories = context.select<AppState, List<AppCategory>>(
      (s) => s.categories,
    );

    if (categories.isEmpty) {
      return SizedBox(height: rowHeight);
    }

    return SizedBox(
      height: rowHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: width * 0.041),
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: width * 0.018),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = _selectedIndex == index;

          return GestureDetector(
            onTap: () {
              setState(() => _selectedIndex = index);
              widget.onCategorySelected?.call(category);
            },
            child: SizedBox(
              width: itemWidth,
              height: rowHeight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: iconBox,
                    height: iconBox,
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(iconBox * 0.22),
                      border: isSelected
                          ? Border.all(color: AppColors.primaryGreen, width: 1.5)
                          : Border.all(
                              color: AppColors.borderLight.withValues(alpha: 0.8),
                            ),
                      boxShadow: isSelected
                          ? [
                              BoxShadow(
                                color: AppColors.primaryGreen.withValues(alpha: 0.12),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Icon(
                      category.icon,
                      color: AppColors.textPrimary,
                      size: iconBox * 0.44,
                    ),
                  ),
                  SizedBox(height: labelGap),
                  SizedBox(
                    height: labelBlockHeight,
                    child: Text(
                      category.label,
                      style: TextStyle(
                        fontSize: labelFontSize,
                        height: labelLineHeight,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected
                            ? AppColors.primaryGreen
                            : AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: maxLabelLines,
                      overflow: TextOverflow.ellipsis,
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
