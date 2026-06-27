import 'package:flutter/material.dart';

/// Conserve l'état d'un onglet (scroll, formulaires, carte…) et isole
/// les repeintures quand un autre onglet se met à jour.
class CachedTabScreen extends StatefulWidget {
  const CachedTabScreen({
    super.key,
    required this.tabId,
    required this.child,
  });

  final String tabId;
  final Widget child;

  @override
  State<CachedTabScreen> createState() => _CachedTabScreenState();
}

class _CachedTabScreenState extends State<CachedTabScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return RepaintBoundary(
      child: KeyedSubtree(
        key: PageStorageKey<String>(widget.tabId),
        child: widget.child,
      ),
    );
  }
}
