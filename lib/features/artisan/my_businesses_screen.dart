import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/business.dart';
import '../../state/app_state.dart';
import '../../widgets/ux_helpers.dart';
import 'business_form_screen.dart';
import 'widgets/artisan_sub_page_layout.dart';
import 'widgets/business_card.dart';
import 'widgets/publish_business_helper.dart';

class MyBusinessesScreen extends StatefulWidget {
  const MyBusinessesScreen({super.key, this.onAddBusiness});

  final VoidCallback? onAddBusiness;

  @override
  State<MyBusinessesScreen> createState() => _MyBusinessesScreenState();
}

class _MyBusinessesScreenState extends State<MyBusinessesScreen> {
  bool _showPublished = true;

  Future<void> _handlePublishToggle(
    BuildContext context,
    AppState state,
    Business business,
  ) async {
    if (business.id == null) return;
    await handleBusinessPublishToggle(
      context,
      state: state,
      businessId: business.id!,
      isDraft: business.isDraft,
      name: business.name,
      onPublished: () {
        if (mounted) setState(() => _showPublished = true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Selector<AppState, (List<Business>, int)>(
      selector: (_, state) => (state.businesses, state.businesses.length),
      builder: (context, snapshot, _) {
        final state = context.read<AppState>();
        final businesses = _showPublished
            ? state.businessesByDraft(false)
            : state.businessesByDraft(true);

        return ArtisanSubPageLayout(
      title: 'Mes commerces',
      subtitle:
          '${state.businesses.length} commerce${state.businesses.length > 1 ? 's' : ''} enregistré${state.businesses.length > 1 ? 's' : ''}',
      onRefresh: () => context.read<AppState>().refresh(),
          headerBottom: Material(
            color: Colors.transparent,
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.onAddBusiness,
                icon: Icon(Iconsax.add, size: width * 0.048),
                label: const Text('Ajouter un commerce'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentYellow,
                  foregroundColor: AppColors.textPrimary,
                  elevation: 0,
                  padding: EdgeInsets.symmetric(vertical: width * 0.032),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _FilterChip(
                  label: 'Publiés',
                  count: state.publishedCount,
                  isActive: _showPublished,
                  onTap: () {
                    AppHaptics.selection();
                    setState(() => _showPublished = true);
                  },
                ),
              ),
              SizedBox(width: width * 0.025),
              Expanded(
                child: _FilterChip(
                  label: 'Brouillons',
                  count: state.draftCount,
                  isActive: !_showPublished,
                  onTap: () {
                    AppHaptics.selection();
                    setState(() => _showPublished = false);
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: width * 0.035),
          if (businesses.isEmpty)
            AppEmptyState(
              icon: Iconsax.shop,
              title: _showPublished
                  ? 'Aucun commerce publié'
                  : 'Aucun brouillon',
              subtitle: _showPublished
                  ? 'Publiez un commerce pour être visible par les clients.'
                  : 'Les commerces non publiés apparaîtront ici.',
              actionLabel: widget.onAddBusiness != null
                  ? 'Ajouter un commerce'
                  : null,
              onAction: widget.onAddBusiness,
            )
          else
            ...businesses.map(
              (b) => BusinessCard(
                business: b,
                onPublishToggle: b.id == null
                    ? null
                    : () => _handlePublishToggle(context, state, b),
                onEdit: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => BusinessFormScreen(business: b),
                  ),
                ),
              ),
            ),
        ],
      ),
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Material(
      color: isActive ? AppColors.primaryGreen : AppColors.white,
      borderRadius: BorderRadius.circular(12),
      elevation: isActive ? 0 : 1,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: width * 0.028,
            horizontal: width * 0.03,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: width * 0.032,
                  fontWeight: FontWeight.w600,
                  color: isActive ? AppColors.white : AppColors.textPrimary,
                ),
              ),
              SizedBox(width: width * 0.015),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.018,
                  vertical: width * 0.006,
                ),
                decoration: BoxDecoration(
                  color: isActive
                      ? AppColors.white.withValues(alpha: 0.25)
                      : AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    fontSize: width * 0.028,
                    fontWeight: FontWeight.w700,
                    color: isActive ? AppColors.white : AppColors.primaryGreen,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
