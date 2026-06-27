import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// Assets et identité visuelle Faso Tuuma.
class AppAssets {
  static const headerPattern = 'assets/images/bg2.png';
  static const logo = 'assets/images/logo.png';
  static const appName = 'Faso Tuuma';
}

/// Fond du header vert avec le motif Faso Tuuma.
class HeaderPatternBackground extends StatelessWidget {
  const HeaderPatternBackground({
    super.key,
    required this.child,
    this.bottomPadding = 0,
  });

  final Widget child;
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.primaryGreen,
        image: DecorationImage(
          image: AssetImage(AppAssets.headerPattern),
          fit: BoxFit.cover,
          alignment: Alignment.center,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: bottomPadding),
          child: child,
        ),
      ),
    );
  }
}
