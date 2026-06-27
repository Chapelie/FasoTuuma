import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../features/client/widgets/client_page_header.dart';
import '../../features/home/artisan_detail_screen.dart';
import '../../models/app_notification.dart';
import '../../state/app_state.dart';
import '../../widgets/shared_ui.dart';
import '../../widgets/ux_helpers.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return ClientPushedPageLayout(
      title: 'Notifications',
      subtitle: 'Vos alertes et messages',
      scrollable: false,
      headerActions: Selector<AppState, int>(
        selector: (_, state) => state.unreadNotificationCount,
        builder: (context, unread, _) {
          if (unread == 0) return const SizedBox.shrink();
          return TextButton(
            onPressed: () async {
              AppHaptics.selection();
              await context.read<AppState>().markAllNotificationsRead();
              if (context.mounted) {
                AppSnackBar.success(context, 'Toutes les notifications lues');
              }
            },
            child: Text(
              'Tout lire',
              style: TextStyle(
                color: AppColors.white,
                fontSize: width * 0.032,
                fontWeight: FontWeight.w600,
              ),
            ),
          );
        },
      ),
      child: Selector<AppState, List<AppNotification>>(
        selector: (_, state) => state.notifications,
        builder: (context, notifications, _) {
          if (notifications.isEmpty) {
            return const Center(
              child: AppEmptyState(
                icon: Iconsax.notification,
                title: 'Aucune notification',
                subtitle: 'Vos alertes artisans et messages apparaîtront ici.',
              ),
            );
          }

          return RefreshIndicator(
            color: AppColors.primaryGreen,
            onRefresh: () => context.read<AppState>().refresh(),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                width * 0.041,
                width * 0.03,
                width * 0.041,
                width * 0.02,
              ),
              itemCount: notifications.length,
              separatorBuilder: (context, index) => SizedBox(height: width * 0.025),
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return _NotificationTile(
                  notification: notification,
                  onTap: () => _handleTap(context, notification),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _handleTap(
    BuildContext context,
    AppNotification notification,
  ) async {
    AppHaptics.light();
    if (notification.id != null && !notification.isRead) {
      await context.read<AppState>().markNotificationRead(notification.id!);
    }

    if (!context.mounted) return;

    final artisanId = notification.artisanId;
    if (artisanId != null) {
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ArtisanDetailScreen(artisanId: artisanId),
        ),
      );
    }
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final iconData = _iconForType(notification.type);
    final iconColor = _colorForType(notification.type);

    return Material(
      color: notification.isRead ? AppColors.white : AppColors.lightGreenBg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: appCardDecoration(radius: 14).copyWith(
            color: notification.isRead ? AppColors.white : AppColors.lightGreenBg,
          ),
          padding: EdgeInsets.all(width * 0.04),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: width * 0.11,
                height: width * 0.11,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(iconData, color: iconColor, size: width * 0.052),
              ),
              SizedBox(width: width * 0.035),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: width * 0.035,
                              fontWeight: notification.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (!notification.isRead)
                          Container(
                            width: width * 0.02,
                            height: width * 0.02,
                            decoration: const BoxDecoration(
                              color: AppColors.notificationBadge,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    SizedBox(height: width * 0.012),
                    Text(
                      notification.body,
                      style: TextStyle(
                        fontSize: width * 0.031,
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: width * 0.018),
                    Text(
                      notification.createdAt,
                      style: TextStyle(
                        fontSize: width * 0.027,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (notification.artisanId != null) ...[
                SizedBox(width: width * 0.015),
                Icon(
                  Iconsax.arrow_right_3,
                  color: AppColors.primaryGreen,
                  size: width * 0.042,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconForType(NotificationType type) {
    switch (type) {
      case NotificationType.review:
        return Iconsax.star1;
      case NotificationType.promotion:
        return Iconsax.tag;
      case NotificationType.artisanNearby:
        return Iconsax.location;
      case NotificationType.message:
        return Iconsax.message;
      case NotificationType.system:
        return Iconsax.info_circle;
    }
  }

  Color _colorForType(NotificationType type) {
    switch (type) {
      case NotificationType.review:
        return AppColors.starYellow;
      case NotificationType.promotion:
        return AppColors.accentOrange;
      case NotificationType.artisanNearby:
        return AppColors.primaryGreen;
      case NotificationType.message:
        return const Color(0xFF1565C0);
      case NotificationType.system:
        return AppColors.textSecondary;
    }
  }
}
