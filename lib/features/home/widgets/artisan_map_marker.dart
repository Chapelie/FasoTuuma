import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/artisan.dart';

class ArtisanMapMarker extends StatelessWidget {
  const ArtisanMapMarker({
    super.key,
    required this.artisan,
    this.selected = false,
    this.onTap,
  });

  final Artisan artisan;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final size = selected ? width * 0.105 : width * 0.088;
    final pinColor = selected ? AppColors.accentYellow : AppColors.primaryGreen;
    final iconColor = selected ? AppColors.textPrimary : AppColors.white;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedScale(
        scale: selected ? 1.12 : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: pinColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.white,
                  width: selected ? 3 : 2.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: selected ? 0.3 : 0.22),
                    blurRadius: selected ? 8 : 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                artisan.fallbackIcon,
                color: iconColor,
                size: size * 0.46,
              ),
            ),
            CustomPaint(
              size: Size(size * 0.32, size * 0.38),
              painter: _PinTailPainter(color: pinColor),
            ),
          ],
        ),
      ),
    );
  }
}

class _PinTailPainter extends CustomPainter {
  const _PinTailPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width / 2, size.height)
      ..lineTo(0, 0)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PinTailPainter oldDelegate) =>
      oldDelegate.color != color;
}
