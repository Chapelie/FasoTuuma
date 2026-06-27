import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/constants/category_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../models/app_category.dart';

/// Feuille de sélection de catégorie (racine → métier), données API.
Future<String?> showCategoryPickerSheet(
  BuildContext context, {
  required List<AppCategory> allCategories,
  String? selectedSlug,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => _CategoryPickerSheet(
      allCategories: allCategories,
      selectedSlug: selectedSlug,
    ),
  );
}

class _CategoryPickerSheet extends StatefulWidget {
  const _CategoryPickerSheet({
    required this.allCategories,
    this.selectedSlug,
  });

  final List<AppCategory> allCategories;
  final String? selectedSlug;

  @override
  State<_CategoryPickerSheet> createState() => _CategoryPickerSheetState();
}

class _CategoryPickerSheetState extends State<_CategoryPickerSheet> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final roots = CategoryAssets.roots(widget.allCategories);
    final leaves = CategoryAssets.leaves(widget.allCategories);
    final q = _query.trim().toLowerCase();

    final filteredLeaves = q.isEmpty
        ? leaves
        : leaves.where((c) => c.name.toLowerCase().contains(q)).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      minChildSize: 0.45,
      maxChildSize: 0.95,
      builder: (context, scrollCtrl) {
        return Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(width * 0.045, width * 0.03, width * 0.045, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: width * 0.1,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderLight,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  SizedBox(height: width * 0.035),
                  Text(
                    'Votre activité',
                    style: TextStyle(
                      fontSize: width * 0.045,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: width * 0.01),
                  Text(
                    'Choisissez le métier qui correspond le mieux à votre commerce.',
                    style: TextStyle(
                      fontSize: width * 0.032,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: width * 0.03),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Rechercher…',
                      prefixIcon: const Icon(Iconsax.search_normal, color: AppColors.primaryGreen),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Iconsax.close_circle),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: width * 0.02),
            Expanded(
              child: q.isNotEmpty
                  ? _LeafList(
                      scrollCtrl: scrollCtrl,
                      leaves: filteredLeaves,
                      selectedSlug: widget.selectedSlug,
                      onPick: (slug) => Navigator.pop(context, slug),
                    )
                  : ListView(
                      controller: scrollCtrl,
                      padding: EdgeInsets.fromLTRB(
                        width * 0.045,
                        0,
                        width * 0.045,
                        bottom + width * 0.04,
                      ),
                      children: [
                        for (final root in roots) ...[
                          _RootHeader(category: root, width: width),
                          ...leaves
                              .where((l) => l.parentId == root.id)
                              .map(
                                (leaf) => _LeafTile(
                                  category: leaf,
                                  selected: leaf.slug == widget.selectedSlug,
                                  onTap: () => Navigator.pop(context, leaf.slug),
                                ),
                              ),
                          SizedBox(height: width * 0.02),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class CategoryPickerField extends StatelessWidget {
  const CategoryPickerField({
    super.key,
    required this.allCategories,
    required this.selectedSlug,
    required this.onChanged,
    this.validator,
  });

  final List<AppCategory> allCategories;
  final String? selectedSlug;
  final ValueChanged<String> onChanged;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final selected = selectedSlug != null
        ? CategoryAssets.bySlug(CategoryAssets.leaves(allCategories), selectedSlug!)
        : null;

    return FormField<String>(
      initialValue: selectedSlug,
      validator: validator ??
          (v) => v == null || v.isEmpty ? 'Choisissez une catégorie' : null,
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Material(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: () async {
                  final slug = await showCategoryPickerSheet(
                    context,
                    allCategories: allCategories,
                    selectedSlug: selectedSlug,
                  );
                  if (slug != null) {
                    state.didChange(slug);
                    onChanged(slug);
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Type d\'activité',
                    prefixIcon: Icon(
                      selected?.icon ?? Iconsax.element_3,
                      color: AppColors.primaryGreen,
                    ),
                    suffixIcon: const Icon(Iconsax.arrow_down_1, size: 18),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    errorText: state.errorText,
                  ),
                  child: Text(
                    selected?.name ?? 'Appuyez pour choisir',
                    style: TextStyle(
                      color: selected != null
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                      fontWeight:
                          selected != null ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RootHeader extends StatelessWidget {
  const _RootHeader({required this.category, required this.width});

  final AppCategory category;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: width * 0.025, bottom: width * 0.012),
      child: Row(
        children: [
          Icon(category.icon, size: width * 0.045, color: category.color),
          SizedBox(width: width * 0.02),
          Text(
            category.name,
            style: TextStyle(
              fontSize: width * 0.034,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeafTile extends StatelessWidget {
  const _LeafTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final AppCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return ListTile(
      onTap: onTap,
      dense: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      tileColor: selected ? AppColors.lightGreen : null,
      leading: Icon(
        category.icon,
        color: selected ? AppColors.primaryGreen : AppColors.textSecondary,
        size: width * 0.05,
      ),
      title: Text(
        category.name,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.primaryGreen : AppColors.textPrimary,
        ),
      ),
      trailing: selected
          ? Icon(Iconsax.tick_circle, color: AppColors.primaryGreen, size: width * 0.05)
          : null,
    );
  }
}

class _LeafList extends StatelessWidget {
  const _LeafList({
    required this.scrollCtrl,
    required this.leaves,
    required this.selectedSlug,
    required this.onPick,
  });

  final ScrollController scrollCtrl;
  final List<AppCategory> leaves;
  final String? selectedSlug;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    if (leaves.isEmpty) {
      return const Center(child: Text('Aucune catégorie trouvée'));
    }
    return ListView.builder(
      controller: scrollCtrl,
      itemCount: leaves.length,
      itemBuilder: (context, i) {
        final leaf = leaves[i];
        return _LeafTile(
          category: leaf,
          selected: leaf.slug == selectedSlug,
          onTap: () => onPick(leaf.slug),
        );
      },
    );
  }
}
