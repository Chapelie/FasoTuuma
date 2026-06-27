import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/cached_tab_screen.dart';
import '../../widgets/lazy_indexed_stack.dart';
import '../../widgets/ux_helpers.dart';
import 'business_form_screen.dart';
import 'artisan_dashboard_screen.dart';
import 'artisan_profile_screen.dart';
import 'artisan_reviews_screen.dart';
import 'my_businesses_screen.dart';
import 'widgets/artisan_bottom_nav_bar.dart';

class ArtisanShell extends StatefulWidget {
  const ArtisanShell({super.key, this.onBackToClient, this.onLogout});

  final VoidCallback? onBackToClient;
  final VoidCallback? onLogout;

  @override
  State<ArtisanShell> createState() => _ArtisanShellState();
}

class _ArtisanShellState extends State<ArtisanShell> {
  int _currentIndex = 0;

  void _openAddBusiness() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const BusinessFormScreen(),
      ),
    );
  }

  void _switchTab(int index) {
    AppHaptics.selection();
    setState(() => _currentIndex = index);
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
      backgroundColor: AppColors.screenBg,
      extendBody: true,
      body: LazyIndexedStack(
        index: _currentIndex,
        children: [
          _tab(
            0,
            'artisan_dashboard',
            ArtisanDashboardScreen(
              onAddBusiness: _openAddBusiness,
              onSeeBusinesses: () => _switchTab(1),
            ),
          ),
          _tab(
            1,
            'artisan_businesses',
            MyBusinessesScreen(onAddBusiness: _openAddBusiness),
          ),
          _tab(2, 'artisan_reviews', const ArtisanReviewsScreen()),
          _tab(
            3,
            'artisan_profile',
            ArtisanProfileScreen(
              onBackToClient: widget.onBackToClient,
              onManageBusinesses: () => _switchTab(1),
              onLogout: widget.onLogout,
            ),
          ),
        ],
      ),
      bottomNavigationBar: ArtisanBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _switchTab,
      ),
    );
  }
}
