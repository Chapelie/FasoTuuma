import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/profile/login_screen.dart';
import '../../state/app_state.dart';

/// Vérifie la connexion avant d'accéder à une fonctionnalité protégée.
abstract final class AuthGuard {
  AuthGuard._();

  /// Retourne `true` si l'utilisateur est connecté (ou vient de se connecter).
  static Future<bool> requireLogin(
    BuildContext context, {
    VoidCallback? onSuccess,
  }) async {
    if (context.read<AppState>().isLoggedIn) return true;

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => LoginScreen(
          onSuccess: onSuccess,
        ),
      ),
    );

    if (!context.mounted) return false;
    return result == true || context.read<AppState>().isLoggedIn;
  }
}
