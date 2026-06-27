import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_guard.dart';
import '../../services/deep_link_service.dart';
import '../../state/app_state.dart';
import '../../widgets/ux_helpers.dart';
import '../artisan/artisan_shell.dart';
import '../main/client_shell.dart';

enum AppMode { client, artisan }

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  AppMode _mode = AppMode.client;
  final _clientShellKey = GlobalKey<ClientShellState>();

  @override
  void initState() {
    super.initState();
    DeepLinkService.instance.init((metierId) {
      if (_mode != AppMode.client) {
        DeepLinkService.instance.pendingMetierId = metierId;
        return;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _clientShellKey.currentState?.openCommerceFromLink(metierId);
      });
    });
  }

  Future<void> _switchToArtisan() async {
    final state = context.read<AppState>();
    if (!state.isLoggedIn) {
      final ok = await AuthGuard.requireLogin(context);
      if (!ok || !mounted) return;
    }

    final appState = context.read<AppState>();
    if (!appState.isLoggedIn) return;

    final profile = appState.clientProfile ?? appState.artisanProfile;

    if (profile?.isArtisan != true) {
      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(
          child: Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Activation de l\'espace artisan…'),
                ],
              ),
            ),
          ),
        ),
      );

      final err = await appState.becomeArtisan();

      if (mounted) Navigator.of(context, rootNavigator: true).pop();

      if (!mounted) return;
      if (err != null) {
        AppSnackBar.info(context, err);
        return;
      }
    }

    AppHaptics.light();
    setState(() => _mode = AppMode.artisan);
    if (!mounted) return;
    AppSnackBar.success(context, 'Bienvenue dans l\'espace artisan');
  }

  void _switchToClient() {
    AppHaptics.light();
    setState(() => _mode = AppMode.client);
  }

  void _onLogout() {
    setState(() => _mode = AppMode.client);
    _clientShellKey.currentState?.goToHome();
  }

  @override
  Widget build(BuildContext context) {
    return Selector<AppState, bool>(
      selector: (_, state) => state.isInitialLoading,
      builder: (context, loading, _) {
        if (loading) {
          return const AppLoadingScreen();
        }

        if (_mode == AppMode.artisan) {
          return ArtisanShell(
            onBackToClient: _switchToClient,
            onLogout: _onLogout,
          );
        }

        return ClientShell(
          key: _clientShellKey,
          onBecomeArtisan: _switchToArtisan,
          onLogout: _onLogout,
        );
      },
    );
  }
}
