import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../models/app_settings.dart';
import '../../state/app_state.dart';
import '../../widgets/app_pushed_page_layout.dart';
import '../../widgets/shared_ui.dart';
import '../../widgets/ux_helpers.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.isArtisan = false});

  final bool isArtisan;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Selector<AppState, AppSettings>(
      selector: (_, state) => state.settings,
      builder: (context, settings, _) {
        return AppPushedPageLayout(
          isArtisan: isArtisan,
          title: 'Paramètres',
          subtitle: 'Notifications et préférences',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Notifications',
                style: TextStyle(
                  fontSize: width * 0.034,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: width * 0.025),
              Container(
                decoration: appCardDecoration(radius: 14),
                child: Column(
                  children: [
                    _SwitchTile(
                      title: 'Activer les notifications',
                      subtitle: 'Recevoir des alertes sur votre appareil',
                      value: settings.notificationsEnabled,
                      onChanged: (v) => _update(context, settings.copyWith(
                        notificationsEnabled: v,
                        notifyReviews: v ? settings.notifyReviews : false,
                        notifyPromotions: v ? settings.notifyPromotions : false,
                      )),
                    ),
                    if (settings.notificationsEnabled) ...[
                      const Divider(height: 1),
                      _SwitchTile(
                        title: 'Nouveaux avis',
                        subtitle: 'Quand un client laisse un avis',
                        value: settings.notifyReviews,
                        onChanged: (v) => _update(
                          context,
                          settings.copyWith(notifyReviews: v),
                        ),
                      ),
                      const Divider(height: 1),
                      _SwitchTile(
                        title: 'Promotions & actualités',
                        subtitle: 'Offres et nouveautés Faso Tuuma',
                        value: settings.notifyPromotions,
                        onChanged: (v) => _update(
                          context,
                          settings.copyWith(notifyPromotions: v),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(height: width * 0.05),
              Text(
                'Application',
                style: TextStyle(
                  fontSize: width * 0.034,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textSecondary,
                ),
              ),
              SizedBox(height: width * 0.025),
              Container(
                decoration: appCardDecoration(radius: 14),
                padding: EdgeInsets.all(width * 0.04),
                child: Row(
                  children: [
                    Icon(Iconsax.mobile, color: AppColors.primaryGreen, size: width * 0.06),
                    SizedBox(width: width * 0.03),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Version 1.0.0',
                            style: TextStyle(
                              fontSize: width * 0.035,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Données 100 % locales sur cet appareil',
                            style: TextStyle(
                              fontSize: width * 0.028,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          SizedBox(height: width * 0.006),
                          Text(
                            'Aucune synchronisation serveur — tout est lu depuis SQLite.',
                            style: TextStyle(
                              fontSize: width * 0.026,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _update(BuildContext context, AppSettings newSettings) async {
    AppHaptics.selection();
    await context.read<AppState>().updateSettings(newSettings);
    if (context.mounted) {
      AppSnackBar.success(context, 'Paramètres enregistrés');
    }
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SwitchListTile(
      title: Text(
        title,
        style: TextStyle(
          fontSize: width * 0.035,
          fontWeight: FontWeight.w600,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(fontSize: width * 0.028, color: AppColors.textSecondary),
      ),
      value: value,
      activeThumbColor: AppColors.primaryGreen,
      onChanged: onChanged,
    );
  }
}
