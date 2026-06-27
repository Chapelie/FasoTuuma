import 'package:flutter/material.dart';

import '../features/artisan/widgets/artisan_sub_page_layout.dart';
import '../features/client/widgets/client_page_header.dart';

/// Header vert unifié — client (corps blanc) ou artisan (corps gris).
class AppPushedPageLayout extends StatelessWidget {
  const AppPushedPageLayout({
    super.key,
    required this.title,
    this.subtitle,
    required this.child,
    this.isArtisan = false,
    this.headerActions,
    this.scrollable = true,
    this.onRefresh,
  });

  final String title;
  final String? subtitle;
  final Widget child;
  final bool isArtisan;
  final Widget? headerActions;
  final bool scrollable;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    if (isArtisan) {
      return ArtisanPushedPageLayout(
        title: title,
        subtitle: subtitle,
        scrollable: scrollable,
        child: child,
      );
    }
    return ClientPushedPageLayout(
      title: title,
      subtitle: subtitle,
      headerActions: headerActions,
      scrollable: scrollable,
      onRefresh: onRefresh,
      child: child,
    );
  }
}
