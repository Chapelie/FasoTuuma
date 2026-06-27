import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../features/home/artisan_detail_screen.dart';
import '../../state/app_state.dart';
import '../../widgets/favorite_artisan_card.dart';
import '../../widgets/ux_helpers.dart';
import '../client/widgets/client_page_header.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, this.onExplore});

  final VoidCallback? onExplore;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Selector<AppState, List<int>>(
      selector: (_, state) => state.favoriteArtisans
          .map((a) => a.id)
          .whereType<int>()
          .toList(growable: false),
      builder: (context, favoriteIds, _) {
        final favorites = context.read<AppState>().favoriteArtisans;
        final countLabel =
            '${favorites.length} artisan${favorites.length > 1 ? 's' : ''} enregistré${favorites.length > 1 ? 's' : ''}';

        return ClientSubPageLayout(
          title: 'Mes favoris',
          subtitle: countLabel,
          onRefresh: () => context.read<AppState>().refresh(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.all(width * 0.035),
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Iconsax.heart5,
                      color: AppColors.primaryGreen,
                      size: width * 0.055,
                    ),
                    SizedBox(width: width * 0.025),
                    Expanded(
                      child: Text(
                        'Retrouvez ici vos artisans préférés pour les contacter rapidement.',
                        style: TextStyle(
                          fontSize: width * 0.031,
                          color: AppColors.textPrimary,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: width * 0.035),
              if (favorites.isEmpty)
                AppEmptyState(
                  icon: Iconsax.heart,
                  title: 'Aucun favori pour le moment',
                  subtitle:
                      'Appuyez sur le cœur d\'une fiche artisan pour l\'enregistrer ici.',
                  actionLabel:
                      onExplore != null ? 'Explorer les artisans' : null,
                  onAction: onExplore,
                )
              else
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: favorites.length,
                  itemBuilder: (context, index) {
                    final artisan = favorites[index];
                    return FavoriteArtisanCard(
                      artisan: artisan,
                      onTap: artisan.id == null
                          ? null
                          : () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ArtisanDetailScreen(
                                    artisanId: artisan.id!,
                                  ),
                                ),
                              ),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
