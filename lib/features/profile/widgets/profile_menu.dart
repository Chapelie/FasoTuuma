import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_colors.dart';
import '../../../state/app_state.dart';
import '../../../widgets/shared_ui.dart';
import '../../../widgets/ux_helpers.dart';

class ProfileMenuGroup extends StatelessWidget {
  const ProfileMenuGroup({super.key, required this.items});

  final List<ProfileMenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: appCardDecoration(radius: 14),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final isLast = entry.key == items.length - 1;
          return Column(
            children: [
              entry.value,
              if (!isLast)
                Divider(
                  height: 1,
                  indent: MediaQuery.sizeOf(context).width * 0.14,
                  color: AppColors.borderLight.withValues(alpha: 0.7),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class ProfileMenuItem extends StatelessWidget {
  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.label,
    this.highlight = false,
    this.isDestructive = false,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final bool highlight;
  final bool isDestructive;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final color = isDestructive
        ? Colors.red.shade600
        : highlight
            ? AppColors.primaryGreen
            : AppColors.textPrimary;

    return Material(
      color: highlight ? AppColors.lightGreenBg : AppColors.white,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                AppHaptics.light();
                onTap!();
              },
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.04,
            vertical: width * 0.038,
          ),
          child: Row(
            children: [
              Icon(icon, color: color, size: width * 0.052),
              SizedBox(width: width * 0.035),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: width * 0.035,
                    fontWeight: highlight ? FontWeight.w600 : FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
              if (onTap != null)
                Icon(
                  Iconsax.arrow_right_3,
                  color: AppColors.textMuted,
                  size: width * 0.042,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

void openProfilePage(BuildContext context, Widget page) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => page),
  );
}

Future<void> handleLogout(BuildContext context, {VoidCallback? onDone}) async {
  final confirmed = await confirmDialog(
    context,
    title: 'Déconnexion',
    message: 'Voulez-vous vraiment vous déconnecter ?',
    confirmLabel: 'Déconnexion',
    isDestructive: true,
  );
  if (!confirmed || !context.mounted) return;
  await context.read<AppState>().logout();
  onDone?.call();
}
