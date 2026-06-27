import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/header_pattern_background.dart';
import '../../../widgets/ux_helpers.dart';

/// Header vert écrans secondaires client — sans logo.
class ClientPageHeader extends StatelessWidget {
  const ClientPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.bottom,
    this.showBackButton = false,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? bottom;
  final bool showBackButton;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width * 0.041;
    final searchLift = bottom != null ? width * 0.115 * 0.38 : 0.0;
    final hasFloatingBottom = bottom != null;

    final titleBlock = HeaderPatternBackground(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          horizontalPadding,
          10,
          horizontalPadding,
          hasFloatingBottom ? width * 0.035 : width * 0.04,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (showBackButton) ...[
                  Material(
                    color: AppColors.white.withValues(alpha: 0.18),
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () {
                        AppHaptics.light();
                        Navigator.of(context).maybePop();
                      },
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: width * 0.1,
                        height: width * 0.1,
                        child: Icon(
                          Iconsax.arrow_left,
                          color: AppColors.white,
                          size: width * 0.052,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.03),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: width * 0.05,
                          fontWeight: FontWeight.w700,
                          color: AppColors.white,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: width * 0.012),
                        Text(
                          subtitle!,
                          style: TextStyle(
                            fontSize: width * 0.031,
                            color: AppColors.white.withValues(alpha: 0.88),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) trailing!,
              ],
            ),
          ],
        ),
      ),
    );

    if (!hasFloatingBottom) return titleBlock;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        titleBlock,
        Transform.translate(
          offset: Offset(0, -searchLift),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: bottom!,
          ),
        ),
        SizedBox(height: width * 0.028),
      ],
    );
  }
}

/// Bande blanche arrondie sous le header client (réutilisable hors layout).
class ClientHeaderWhiteCurve extends StatelessWidget {
  const ClientHeaderWhiteCurve({super.key, this.topRadius});

  final double? topRadius;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final radius = topRadius ?? width * 0.07;
    return Container(
      height: radius,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(radius),
          topRight: Radius.circular(radius),
        ),
      ),
    );
  }
}

/// Bande blanche arrondie sous le header (sans chevaucher le sous-titre).
class _HeaderWhiteCurve extends StatelessWidget {
  const _HeaderWhiteCurve({required this.topRadius});

  final double topRadius;

  @override
  Widget build(BuildContext context) {
    return ClientHeaderWhiteCurve(topRadius: topRadius);
  }
}

/// Layout standard : header vert + corps blanc/gris avec encoche.
class ClientSubPageLayout extends StatelessWidget {
  const ClientSubPageLayout({
    super.key,
    required this.title,
    this.subtitle,
    this.headerBottom,
    required this.child,
    this.onRefresh,
  });

  final String title;
  final String? subtitle;
  final Widget? headerBottom;
  final Widget child;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final whiteOverlap = width * 0.038;
    final topRadius = width * 0.07;
    final curveHeight = whiteOverlap + topRadius;
    final hasFloatingSearch = headerBottom != null;
    final bottomNavSpace = width * 0.22 + MediaQuery.paddingOf(context).bottom;

    final header = hasFloatingSearch
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: -whiteOverlap,
                child: Container(
                  height: curveHeight,
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(topRadius),
                      topRight: Radius.circular(topRadius),
                    ),
                  ),
                ),
              ),
              ClientPageHeader(
                title: title,
                subtitle: subtitle,
                bottom: headerBottom,
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClientPageHeader(
                title: title,
                subtitle: subtitle,
              ),
              _HeaderWhiteCurve(topRadius: topRadius),
            ],
          );

    return Column(
      children: [
        header,
        Expanded(
          child: ColoredBox(
            color: AppColors.white,
            child: onRefresh != null
                ? RefreshIndicator(
                    color: AppColors.primaryGreen,
                    onRefresh: onRefresh!,
                    child: _buildScrollBody(
                      width: width,
                      whiteOverlap: whiteOverlap,
                      bottomNavSpace: bottomNavSpace,
                      hasFloatingSearch: hasFloatingSearch,
                    ),
                  )
                : _buildScrollBody(
                    width: width,
                    whiteOverlap: whiteOverlap,
                    bottomNavSpace: bottomNavSpace,
                    hasFloatingSearch: hasFloatingSearch,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildScrollBody({
    required double width,
    required double whiteOverlap,
    required double bottomNavSpace,
    required bool hasFloatingSearch,
  }) {
    final topPad = hasFloatingSearch
        ? whiteOverlap + width * 0.01
        : width * 0.03;

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: EdgeInsets.fromLTRB(
        width * 0.041,
        topPad,
        width * 0.041,
        bottomNavSpace,
      ),
      child: child,
    );
  }
}

/// Layout pour écrans poussés (Paramètres, Aide…) : header motif + retour.
class ClientPushedPageLayout extends StatelessWidget {
  const ClientPushedPageLayout({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.headerActions,
    this.scrollable = true,
    this.onRefresh,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? headerActions;
  final bool scrollable;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final topRadius = width * 0.07;
    final bottomPad = width * 0.05 + MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.screenBg,
      body: Column(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClientPageHeader(
                title: title,
                subtitle: subtitle,
                showBackButton: true,
                trailing: headerActions,
              ),
              _HeaderWhiteCurve(topRadius: topRadius),
            ],
          ),
          Expanded(
            child: ColoredBox(
              color: AppColors.white,
              child: scrollable
                  ? (onRefresh != null
                      ? RefreshIndicator(
                          color: AppColors.primaryGreen,
                          onRefresh: onRefresh!,
                          child: SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(
                              parent: BouncingScrollPhysics(),
                            ),
                            padding: EdgeInsets.fromLTRB(
                              width * 0.041,
                              width * 0.03,
                              width * 0.041,
                              bottomPad,
                            ),
                            child: child,
                          ),
                        )
                      : SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            width * 0.041,
                            width * 0.03,
                            width * 0.041,
                            bottomPad,
                          ),
                          child: child,
                        ))
                  : Padding(
                      padding: EdgeInsets.only(bottom: bottomPad),
                      child: child,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
