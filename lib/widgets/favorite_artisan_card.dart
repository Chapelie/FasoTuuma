import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../core/auth/auth_guard.dart';
import '../features/home/widgets/artisan_card.dart';
import '../models/artisan.dart';
import '../state/app_state.dart';
import 'ux_helpers.dart';

/// Carte artisan dont seul le cœur favori écoute les changements de favoris.
class FavoriteArtisanCard extends StatelessWidget {
  const FavoriteArtisanCard({
    super.key,
    required this.artisan,
    this.distanceLabel,
    this.onTap,
    this.onLocationTap,
  });

  final Artisan artisan;
  final String? distanceLabel;
  final VoidCallback? onTap;
  final VoidCallback? onLocationTap;

  @override
  Widget build(BuildContext context) {
    final id = artisan.id;
    if (id == null) {
      return ArtisanCard(
        artisan: artisan,
        distanceLabel: distanceLabel,
        onTap: onTap,
        onLocationTap: onLocationTap,
      );
    }

    return Selector<AppState, bool>(
      selector: (_, state) => state.isFavorite(id),
      builder: (context, isFavorite, _) {
        return RepaintBoundary(
          child: ArtisanCard(
            key: ValueKey(id),
            artisan: artisan,
            distanceLabel: distanceLabel,
            isFavorite: isFavorite,
            onTap: onTap,
            onLocationTap: onLocationTap,
            onFavoriteToggle: () => _toggle(context, id),
          ),
        );
      },
    );
  }

  Future<void> _toggle(BuildContext context, int artisanId) async {
    if (!context.read<AppState>().isLoggedIn) {
      final ok = await AuthGuard.requireLogin(context);
      if (!ok || !context.mounted) return;
    }
    final added = await context.read<AppState>().toggleFavorite(artisanId);
    if (!context.mounted) return;
    AppHaptics.selection();
    AppSnackBar.show(
      context,
      message: added ? 'Ajouté aux favoris' : 'Retiré des favoris',
      icon: added ? Iconsax.heart5 : Iconsax.heart,
    );
  }
}
