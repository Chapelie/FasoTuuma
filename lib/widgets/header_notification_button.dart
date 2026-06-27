import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../core/auth/auth_guard.dart';
import '../core/theme/app_colors.dart';
import '../features/notifications/notifications_screen.dart';
import '../state/app_state.dart';
import 'ux_helpers.dart';

/// Cloche de notification pour le header vert (badge orange).
class HeaderNotificationButton extends StatelessWidget {
  const HeaderNotificationButton({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final iconSize = width * 0.058;
    final badgeSize = width * 0.044;
    final loggedIn = context.select<AppState, bool>((s) => s.isLoggedIn);

    return Selector<AppState, int>(
      selector: (_, state) =>
          state.isLoggedIn ? state.unreadNotificationCount : 0,
      builder: (context, count, _) {
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () async {
              AppHaptics.light();
              if (!loggedIn) {
                final ok = await AuthGuard.requireLogin(context);
                if (!ok || !context.mounted) return;
              }
              if (!context.mounted) return;
              await Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: EdgeInsets.all(width * 0.012),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    Iconsax.notification,
                    color: AppColors.white,
                    size: iconSize,
                  ),
                  if (count > 0)
                    Positioned(
                      right: -5,
                      top: -5,
                      child: Container(
                        width: badgeSize,
                        height: badgeSize,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: AppColors.notificationBadge,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          count > 9 ? '9+' : '$count',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: width * 0.026,
                            fontWeight: FontWeight.w700,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
