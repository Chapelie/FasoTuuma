import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/header_pattern_background.dart';
import '../../../widgets/shared_ui.dart';
import '../../../widgets/ux_helpers.dart';

/// Header vert pour les écrans secondaires artisan.
class ArtisanPageHeader extends StatelessWidget {
  const ArtisanPageHeader({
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
    final hasFloatingBottom = bottom != null;
    final floatLift = width * 0.055;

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
          offset: Offset(0, -floatLift),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Material(
              color: AppColors.white,
              elevation: 5,
              shadowColor: Colors.black.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: bottom!,
            ),
          ),
        ),
        SizedBox(height: width * 0.032),
      ],
    );
  }
}

class _HeaderBodyCurve extends StatelessWidget {
  const _HeaderBodyCurve({required this.topRadius});

  final double topRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: topRadius,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.screenBg,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(topRadius),
          topRight: Radius.circular(topRadius),
        ),
      ),
    );
  }
}

/// Layout standard artisan : header vert + corps gris avec encoche.
class ArtisanSubPageLayout extends StatelessWidget {
  const ArtisanSubPageLayout({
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
    final overlap = width * 0.038;
    final topRadius = width * 0.07;
    final curveHeight = overlap + topRadius;
    final floatReserve = width * 0.055;
    final hasFloatingBottom = headerBottom != null;
    final bottomNavSpace = width * 0.22 + MediaQuery.paddingOf(context).bottom;

    final header = hasFloatingBottom
        ? Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: -overlap,
                child: Container(
                  height: curveHeight,
                  decoration: BoxDecoration(
                    color: AppColors.screenBg,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(topRadius),
                      topRight: Radius.circular(topRadius),
                    ),
                  ),
                ),
              ),
              ArtisanPageHeader(
                title: title,
                subtitle: subtitle,
                bottom: headerBottom,
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ArtisanPageHeader(
                title: title,
                subtitle: subtitle,
              ),
              _HeaderBodyCurve(topRadius: topRadius),
            ],
          );

    return Column(
      children: [
        header,
        Expanded(
          child: ColoredBox(
            color: AppColors.screenBg,
            child: onRefresh != null
                ? RefreshIndicator(
                    color: AppColors.primaryGreen,
                    onRefresh: onRefresh!,
                    child: _buildScrollBody(
                      width: width,
                      overlap: overlap,
                      floatReserve: floatReserve,
                      bottomNavSpace: bottomNavSpace,
                      hasFloatingBottom: hasFloatingBottom,
                    ),
                  )
                : _buildScrollBody(
                    width: width,
                    overlap: overlap,
                    floatReserve: floatReserve,
                    bottomNavSpace: bottomNavSpace,
                    hasFloatingBottom: hasFloatingBottom,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildScrollBody({
    required double width,
    required double overlap,
    required double floatReserve,
    required double bottomNavSpace,
    required bool hasFloatingBottom,
  }) {
    final topPad = hasFloatingBottom
        ? floatReserve + width * 0.04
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

/// Layout pour écrans poussés artisan (formulaire commerce…) : header motif + retour.
class ArtisanPushedPageLayout extends StatelessWidget {
  const ArtisanPushedPageLayout({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.scrollable = true,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final topRadius = width * 0.07;
    final bottomPad = width * 0.05 + MediaQuery.paddingOf(context).bottom;
    final horizontalPad = width * 0.041;

    return Scaffold(
      backgroundColor: AppColors.screenBg,
      body: Column(
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ArtisanPageHeader(
                title: title,
                subtitle: subtitle,
                showBackButton: true,
              ),
              _HeaderBodyCurve(topRadius: topRadius),
            ],
          ),
          Expanded(
            child: ColoredBox(
              color: AppColors.screenBg,
              child: scrollable
                  ? SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        width * 0.03,
                        horizontalPad,
                        bottomPad,
                      ),
                      child: child,
                    )
                  : Padding(
                      padding: EdgeInsets.fromLTRB(
                        horizontalPad,
                        width * 0.03,
                        horizontalPad,
                        bottomPad,
                      ),
                      child: child,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Décoration flottante réutilisable pour widgets du header artisan.
BoxDecoration artisanFloatingHeaderDecoration({double radius = 14}) {
  return headerSearchBarDecoration(radius: radius);
}
