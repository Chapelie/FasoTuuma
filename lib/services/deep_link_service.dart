import 'dart:async';

import 'package:app_links/app_links.dart';

/// Écoute les liens `fasotuuma://commerce/{id}` (partage WhatsApp).
class DeepLinkService {
  DeepLinkService._();

  static final DeepLinkService instance = DeepLinkService._();

  final _appLinks = AppLinks();
  StreamSubscription<Uri>? _subscription;
  void Function(int metierId)? _onCommerce;

  int? pendingMetierId;

  Future<void> init(void Function(int metierId) onCommerce) async {
    _onCommerce = onCommerce;
    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null) _handleUri(initial);

      _subscription ??= _appLinks.uriLinkStream.listen(_handleUri);
    } catch (_) {
      // app_links indisponible (desktop…) — ignoré.
    }
  }

  void _handleUri(Uri uri) {
    final id = _parseCommerceId(uri);
    if (id == null) return;
    pendingMetierId = id;
    _onCommerce?.call(id);
  }

  int? _parseCommerceId(Uri uri) {
    if (uri.scheme == 'fasotuuma' && uri.host == 'commerce') {
      final seg = uri.pathSegments.isNotEmpty
          ? uri.pathSegments.first
          : uri.path.replaceFirst('/', '');
      return int.tryParse(seg);
    }
    if (uri.scheme == 'https' &&
        uri.host.contains('openbangre.com') &&
        uri.pathSegments.length >= 2 &&
        uri.pathSegments.first == 'commerce') {
      return int.tryParse(uri.pathSegments[1]);
    }
    return null;
  }

  void dispose() {
    _subscription?.cancel();
    _subscription = null;
  }
}
