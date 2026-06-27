import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/ux_helpers.dart';

class MapFloatingControls extends StatelessWidget {
  const MapFloatingControls({
    super.key,
    required this.onRecenterUser,
    required this.onFitAll,
    this.showRecenter = true,
  });

  final VoidCallback onRecenterUser;
  final VoidCallback onFitAll;
  final bool showRecenter;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final size = width * 0.11;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showRecenter) ...[
          _MapControlButton(
            icon: Iconsax.gps,
            tooltip: 'Ma position',
            size: size,
            onTap: onRecenterUser,
          ),
          SizedBox(height: width * 0.02),
        ],
        _MapControlButton(
          icon: Iconsax.maximize_4,
          tooltip: 'Voir tous',
          size: size,
          onTap: onFitAll,
        ),
      ],
    );
  }
}

class _MapControlButton extends StatelessWidget {
  const _MapControlButton({
    required this.icon,
    required this.tooltip,
    required this.size,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Material(
      color: AppColors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        onTap: () {
          AppHaptics.light();
          onTap();
        },
        customBorder: const CircleBorder(),
        child: Tooltip(
          message: tooltip,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              color: AppColors.primaryGreen,
              size: width * 0.048,
            ),
          ),
        ),
      ),
    );
  }
}
