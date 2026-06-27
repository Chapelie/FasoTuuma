import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import 'package:doni/core/auth/auth_guard.dart';
import 'package:doni/core/theme/app_colors.dart';
import 'package:doni/core/utils/commerce_share_utils.dart';
import 'package:doni/core/utils/launch_utils.dart';
import 'package:doni/features/client/widgets/client_page_header.dart';
import 'package:doni/features/home/fullscreen_map_screen.dart';
import 'package:doni/features/home/widgets/leave_review_sheet.dart';
import 'package:doni/models/artisan.dart';
import 'package:doni/models/business.dart';
import 'package:doni/state/app_state.dart';
import 'package:doni/widgets/local_image.dart';
import 'package:doni/widgets/shared_ui.dart';
import 'package:doni/widgets/ux_helpers.dart';

class ArtisanDetailScreen extends StatefulWidget {
  const ArtisanDetailScreen({super.key, required this.artisanId});

  final int artisanId;

  @override
  State<ArtisanDetailScreen> createState() => _ArtisanDetailScreenState();
}

class _ArtisanDetailScreenState extends State<ArtisanDetailScreen> {
  bool _initialLoading = false;

  @override
  void initState() {
    super.initState();
    _initialLoading =
        context.read<AppState>().artisanById(widget.artisanId) == null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshDetail());
  }

  Future<void> _refreshDetail() async {
    final state = context.read<AppState>();
    await state.getArtisanById(widget.artisanId);
    await state.loadPublicReviews(widget.artisanId);
    if (state.isLoggedIn) {
      await state.refreshClientReviews();
    }
    if (mounted && _initialLoading) {
      setState(() => _initialLoading = false);
    }
  }

  Future<void> _openReviewSheet(Artisan artisan) async {
    await showLeaveReviewSheet(context, artisan: artisan);
    if (!mounted) return;
    await _refreshDetail();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AppState, (Artisan?, bool, List<Review>)>(
      selector: (_, state) => (
        state.artisanById(widget.artisanId),
        state.isFavorite(widget.artisanId),
        state.publicReviewsForMetier(widget.artisanId),
      ),
      builder: (context, data, _) {
        final artisan = data.$1;
        if (artisan == null) {
          return Scaffold(
            backgroundColor: AppColors.white,
            body: Column(
              children: [
                const ClientPageHeader(
                  title: 'Fiche commerce',
                  subtitle: 'Chargement…',
                  showBackButton: true,
                ),
                const ClientHeaderWhiteCurve(),
                Expanded(
                  child: Center(
                    child: _initialLoading
                        ? const CircularProgressIndicator(
                            color: AppColors.primaryGreen,
                          )
                        : const Text('Commerce introuvable'),
                  ),
                ),
              ],
            ),
          );
        }

        final isFavorite = data.$2;
        final reviews = data.$3;
        final hasReviewed = context.select<AppState, bool>(
          (s) => s.hasReviewedArtisan(widget.artisanId),
        );

        return Scaffold(
          backgroundColor: AppColors.white,
          body: Column(
            children: [
              ClientPageHeader(
                title: artisan.name,
                subtitle: artisan.category,
                showBackButton: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () async {
                        if (!context.read<AppState>().isLoggedIn) {
                          final ok = await AuthGuard.requireLogin(context);
                          if (!ok || !context.mounted) return;
                        }
                        AppHaptics.selection();
                        await context
                            .read<AppState>()
                            .toggleFavorite(widget.artisanId);
                      },
                      icon: Icon(
                        isFavorite ? Iconsax.heart5 : Iconsax.heart,
                        color: AppColors.white,
                        size: MediaQuery.sizeOf(context).width * 0.052,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        AppHaptics.light();
                        _shareArtisan(context, artisan);
                      },
                      icon: Icon(
                        Iconsax.export_3,
                        color: AppColors.white,
                        size: MediaQuery.sizeOf(context).width * 0.052,
                      ),
                    ),
                  ],
                ),
              ),
              const ClientHeaderWhiteCurve(),
              Expanded(
                child: _ArtisanDetailBody(
                  artisan: artisan,
                  reviews: reviews,
                  hasReviewed: hasReviewed,
                  onLeaveReview: () => _openReviewSheet(artisan),
                ),
              ),
              _FicheBottomBar(artisan: artisan),
            ],
          ),
        );
      },
    );
  }

  Future<void> _shareArtisan(BuildContext context, Artisan artisan) async {
    final text = CommerceShareUtils.messageFromArtisan(artisan);
    final ok = await shareTextViaWhatsApp(text);
    if (!context.mounted) return;
    if (ok) {
      AppSnackBar.success(context, 'Ouverture de WhatsApp…');
      return;
    }
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    AppSnackBar.info(context, 'Lien copié — WhatsApp indisponible');
  }
}

class _ArtisanDetailBody extends StatelessWidget {
  const _ArtisanDetailBody({
    required this.artisan,
    required this.reviews,
    required this.hasReviewed,
    required this.onLeaveReview,
  });

  final Artisan artisan;
  final List<Review> reviews;
  final bool hasReviewed;
  final VoidCallback onLeaveReview;

  String get _badgeText {
    if (artisan.rating >= 4 && artisan.reviewCount > 0) {
      return 'Bien noté par la communauté';
    }
    return 'Commerce vérifié';
  }

  int get _extraPhotos {
    final total = artisan.galleryUrls.length;
    if (total <= 1) return 0;
    return total - 1;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width * 0.045;
    final addressText = artisan.addressDescription.isNotEmpty
        ? artisan.addressDescription
        : 'Adresse non renseignée';

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        horizontal,
        0,
        horizontal,
        width * 0.04,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(
              children: [
                LocalImage(
                  imageUrl: artisan.imageUrl,
                  fallbackColor: artisan.fallbackColor,
                  fallbackIcon: artisan.fallbackIcon,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: width * 0.52,
                  iconSize: 72,
                ),
                if (_extraPhotos > 0)
                  Positioned(
                    right: width * 0.03,
                    bottom: width * 0.03,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.028,
                        vertical: width * 0.018,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.gallery,
                            size: width * 0.038,
                            color: AppColors.primaryGreen,
                          ),
                          SizedBox(width: width * 0.012),
                          Text(
                            '+$_extraPhotos',
                            style: TextStyle(
                              fontSize: width * 0.032,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: width * 0.045),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: width * 0.17,
                height: width * 0.17,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderLight),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  artisan.fallbackIcon,
                  color: AppColors.primaryGreen,
                  size: width * 0.085,
                ),
              ),
              SizedBox(width: width * 0.035),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      artisan.name,
                      style: TextStyle(
                        fontSize: width * 0.048,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        height: 1.15,
                      ),
                    ),
                    SizedBox(height: width * 0.008),
                    Text(
                      artisan.category,
                      style: TextStyle(
                        fontSize: width * 0.034,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: width * 0.012),
                    Row(
                      children: [
                        Icon(
                          Iconsax.star1,
                          color: AppColors.starYellow,
                          size: width * 0.042,
                        ),
                        SizedBox(width: width * 0.012),
                        Text(
                          artisan.reviewCount > 0
                              ? '${artisan.rating.toStringAsFixed(1)} (${artisan.reviewCount} avis)'
                              : 'Pas encore d\'avis',
                          style: TextStyle(
                            fontSize: width * 0.032,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: width * 0.018),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: width * 0.028,
                        vertical: width * 0.014,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.lightGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Iconsax.verify,
                            size: width * 0.034,
                            color: AppColors.primaryGreen,
                          ),
                          SizedBox(width: width * 0.015),
                          Flexible(
                            child: Text(
                              _badgeText,
                              style: TextStyle(
                                fontSize: width * 0.028,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryGreen,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: width * 0.045),
          Text(
            'À propos',
            style: TextStyle(
              fontSize: width * 0.038,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: width * 0.02),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(width * 0.04),
            decoration: appCardDecoration(radius: 14),
            child: Text(
              artisan.description.isNotEmpty
                  ? artisan.description
                  : 'Description non renseignée.',
              style: TextStyle(
                fontSize: width * 0.033,
                color: artisan.description.isNotEmpty
                    ? AppColors.textSecondary
                    : AppColors.textMuted,
                height: 1.45,
                fontStyle: artisan.description.isEmpty
                    ? FontStyle.italic
                    : FontStyle.normal,
              ),
            ),
          ),
          SizedBox(height: width * 0.045),
          Container(
            decoration: appCardDecoration(radius: 14),
            child: Column(
              children: [
                _InfoRow(
                  icon: Iconsax.location,
                  label: 'Localisation',
                  value: artisan.location,
                  onTap: () => _openMap(context),
                ),
                const _InfoDivider(),
                _InfoRow(
                  icon: Iconsax.clock,
                  label: 'Horaires',
                  value: artisan.hoursSummary.isNotEmpty
                      ? artisan.hoursSummary
                      : 'Sur rendez-vous',
                ),
                if (artisan.phone.isNotEmpty) ...[
                  const _InfoDivider(),
                  _InfoRow(
                    icon: Iconsax.call,
                    label: 'Téléphone',
                    value: artisan.phone,
                    valueColor: AppColors.primaryGreen,
                    onTap: () => launchPhoneCall(artisan.phone),
                  ),
                ],
                const _InfoDivider(),
                _InfoRow(
                  icon: Iconsax.info_circle,
                  label: 'Adresse',
                  value: addressText,
                ),
              ],
            ),
          ),
          SizedBox(height: width * 0.03),
          Material(
            color: AppColors.lightGreen,
            borderRadius: BorderRadius.circular(12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => _openMap(context),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: width * 0.04,
                  vertical: width * 0.035,
                ),
                child: Row(
                  children: [
                    Icon(
                      Iconsax.map,
                      color: AppColors.primaryGreen,
                      size: width * 0.05,
                    ),
                    SizedBox(width: width * 0.03),
                    Expanded(
                      child: Text(
                        'Voir sur la carte',
                        style: TextStyle(
                          fontSize: width * 0.036,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryGreen,
                        ),
                      ),
                    ),
                    Icon(
                      Iconsax.arrow_right_3,
                      color: AppColors.primaryGreen,
                      size: width * 0.042,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (artisan.services.isNotEmpty) ...[
            SizedBox(height: width * 0.05),
            Text(
              'Prestations',
              style: TextStyle(
                fontSize: width * 0.038,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: width * 0.02),
            ...artisan.services.map(
              (s) => Padding(
                padding: EdgeInsets.only(bottom: width * 0.018),
                child: Row(
                  children: [
                    Icon(
                      Iconsax.box,
                      size: width * 0.04,
                      color: AppColors.primaryGreen,
                    ),
                    SizedBox(width: width * 0.02),
                    Expanded(
                      child: Text(
                        s.name,
                        style: TextStyle(fontSize: width * 0.033),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (!hasReviewed) ...[
            SizedBox(height: width * 0.03),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: onLeaveReview,
                icon: const Icon(Iconsax.star),
                label: const Text('Laisser un avis'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryGreen,
                  side: const BorderSide(color: AppColors.primaryGreen),
                  padding: EdgeInsets.symmetric(vertical: width * 0.032),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
          if (reviews.isNotEmpty) ...[
            SizedBox(height: width * 0.04),
            Text(
              'Avis clients (${reviews.length})',
              style: TextStyle(
                fontSize: width * 0.038,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: width * 0.02),
            ...reviews.take(5).map(
                  (r) => Padding(
                    padding: EdgeInsets.only(bottom: width * 0.025),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                r.userName,
                                style: TextStyle(
                                  fontSize: width * 0.033,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              r.timeAgo,
                              style: TextStyle(
                                fontSize: width * 0.028,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: width * 0.008),
                        StarRatingRow(rating: r.rating, size: width * 0.035),
                        if (r.comment.isNotEmpty) ...[
                          SizedBox(height: width * 0.01),
                          Text(
                            r.comment,
                            style: TextStyle(
                              fontSize: width * 0.032,
                              color: AppColors.textSecondary,
                              fontStyle: FontStyle.italic,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
          ] else if (!hasReviewed) ...[
            SizedBox(height: width * 0.02),
            Text(
              'Soyez le premier à laisser un avis sur ce commerce.',
              style: TextStyle(
                fontSize: width * 0.032,
                color: AppColors.textMuted,
              ),
            ),
          ],
          SizedBox(height: width * 0.02),
        ],
      ),
    );
  }

  void _openMap(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FullscreenMapScreen(
          artisans: [artisan],
          focusArtisan: artisan,
          mapTitle: artisan.name,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.04,
            vertical: width * 0.032,
          ),
          child: Row(
            children: [
              Container(
                width: width * 0.1,
                height: width * 0.1,
                decoration: BoxDecoration(
                  color: AppColors.lightGreen,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: AppColors.primaryGreen,
                  size: width * 0.048,
                ),
              ),
              SizedBox(width: width * 0.035),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: width * 0.034,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: width * 0.006),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: width * 0.031,
                        color: valueColor ?? AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
                Icon(
                  Iconsax.arrow_right_3,
                  color: AppColors.primaryGreen,
                  size: width * 0.04,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoDivider extends StatelessWidget {
  const _InfoDivider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 1,
      color: AppColors.borderLight.withValues(alpha: 0.8),
      indent: 16,
      endIndent: 16,
    );
  }
}

class _FicheBottomBar extends StatelessWidget {
  const _FicheBottomBar({required this.artisan});

  final Artisan artisan;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final hasPhone = artisan.phone.isNotEmpty;

    return Container(
      padding: EdgeInsets.fromLTRB(
        width * 0.04,
        width * 0.025,
        width * 0.04,
        bottom + width * 0.025,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _BottomActionButton(
              icon: Iconsax.call,
              label: 'Appeler',
              outlined: true,
              onPressed:
                  hasPhone ? () => launchPhoneCall(artisan.phone) : null,
            ),
          ),
          SizedBox(width: width * 0.025),
          Expanded(
            flex: 2,
            child: _BottomActionButton(
              icon: FontAwesomeIcons.whatsapp,
              label: 'WhatsApp',
              isFaIcon: true,
              filled: true,
              onPressed:
                  hasPhone ? () => launchWhatsApp(artisan.phone) : null,
            ),
          ),
          SizedBox(width: width * 0.025),
          Expanded(
            child: _BottomActionButton(
              icon: Iconsax.routing,
              label: 'Itinéraire',
              outlined: true,
              onPressed: () => launchDirections(
                latitude: artisan.latitude,
                longitude: artisan.longitude,
                label: artisan.name,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomActionButton extends StatelessWidget {
  const _BottomActionButton({
    required this.icon,
    required this.label,
    this.onPressed,
    this.outlined = false,
    this.filled = false,
    this.isFaIcon = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final bool filled;
  final bool isFaIcon;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final enabled = onPressed != null;

    final bgColor = filled
        ? AppColors.primaryGreen
        : outlined
            ? AppColors.white
            : AppColors.white;
    final fgColor = filled
        ? AppColors.white
        : enabled
            ? AppColors.primaryGreen
            : AppColors.textMuted;
    final border = outlined
        ? BorderSide(
            color: enabled ? AppColors.primaryGreen : AppColors.borderLight,
            width: 1.5,
          )
        : BorderSide.none;

    return Material(
      color: bgColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: border,
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: width * 0.028),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isFaIcon)
                FaIcon(icon, size: width * 0.048, color: fgColor)
              else
                Icon(icon, size: width * 0.048, color: fgColor),
              SizedBox(height: width * 0.01),
              Text(
                label,
                style: TextStyle(
                  fontSize: width * 0.028,
                  fontWeight: FontWeight.w600,
                  color: fgColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
