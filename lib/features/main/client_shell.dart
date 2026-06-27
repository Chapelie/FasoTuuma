import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth/auth_guard.dart';
import '../../core/theme/app_colors.dart';
import '../../services/voice_intent_service.dart';
import '../../state/app_state.dart';
import '../../widgets/cached_tab_screen.dart';
import '../../widgets/lazy_indexed_stack.dart';
import '../../widgets/ux_helpers.dart';
import '../favorites/favorites_screen.dart';
import '../home/home_screen.dart';
import '../home/widgets/app_bottom_nav_bar.dart';
import '../profile/profile_screen.dart';
import '../reviews/my_reviews_screen.dart';
import '../voice_intent/voice_intent_screen.dart';

class ClientShell extends StatefulWidget {
  const ClientShell({
    super.key,
    required this.onBecomeArtisan,
    this.onLogout,
  });

  final VoidCallback onBecomeArtisan;
  final VoidCallback? onLogout;

  @override
  State<ClientShell> createState() => ClientShellState();
}

class ClientShellState extends State<ClientShell> {
  int _currentIndex = 0;
  final _voiceKey = GlobalKey<VoiceIntentScreenState>();
  final _homeKey = GlobalKey<HomeScreenState>();

  /// Onglet 0 = accueil (public). Les autres exigent une connexion.
  static const _publicTabIndex = 0;

  void goToHome() => setState(() => _currentIndex = _publicTabIndex);

  void openCommerceFromLink(int metierId) {
    goToHome();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _homeKey.currentState?.openCommerceFromLink(metierId);
    });
  }

  Future<void> _onNavTap(int index) async {
    if (index == _currentIndex) return;

    if (index != _publicTabIndex && !context.read<AppState>().isLoggedIn) {
      final ok = await AuthGuard.requireLogin(context);
      if (!ok || !mounted) return;
    }

    _switchTab(index);
  }

  void _switchTab(int index) {
    AppHaptics.selection();
    setState(() => _currentIndex = index);
  }

  Future<void> _openVoiceTab() async {
    if (!context.read<AppState>().isLoggedIn) {
      final ok = await AuthGuard.requireLogin(context);
      if (!ok || !mounted) return;
    }
    _switchTab(1);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!VoiceIntentService.instance.isReady) return;
      _voiceKey.currentState?.startListening();
    });
  }

  Future<void> _openProfileTab() async {
    if (!context.read<AppState>().isLoggedIn) {
      final ok = await AuthGuard.requireLogin(context);
      if (!ok || !mounted) return;
    }
    _switchTab(4);
  }

  Widget _tab(int index, String tabId, Widget child) {
    return TickerMode(
      enabled: _currentIndex == index,
      child: CachedTabScreen(tabId: tabId, child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      extendBody: true,
      body: LazyIndexedStack(
        index: _currentIndex,
        children: [
          _tab(
            0,
            'client_home',
            HomeScreen(
              key: _homeKey,
              onOpenVoice: _openVoiceTab,
              onOpenProfile: _openProfileTab,
              onBecomeArtisan: widget.onBecomeArtisan,
            ),
          ),
          _tab(
            1,
            'client_voice',
            VoiceIntentScreen(key: _voiceKey),
          ),
          _tab(
            2,
            'client_favorites',
            FavoritesScreen(onExplore: () => _switchTab(_publicTabIndex)),
          ),
          _tab(3, 'client_reviews', const MyReviewsScreen()),
          _tab(
            4,
            'client_profile',
            ProfileScreen(
              onBecomeArtisan: widget.onBecomeArtisan,
              onLogout: widget.onLogout,
            ),
          ),
        ],
      ),
      bottomNavigationBar: AppBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onNavTap,
      ),
    );
  }
}
