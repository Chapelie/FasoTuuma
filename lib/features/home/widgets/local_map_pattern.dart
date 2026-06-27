import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Fond de carte stylisé pour le mode hors-ligne (sans tuiles réseau).
class LocalMapPattern extends StatelessWidget {
  const LocalMapPattern({super.key});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFE8EEF2),
      child: CustomPaint(
        painter: _LocalMapPatternPainter(),
        size: Size.infinite,
      ),
    );
  }
}

class _LocalMapPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final land = Paint()..color = const Color(0xFFDCE8E4);
    canvas.drawRect(Offset.zero & size, land);

    final grid = Paint()
      ..color = AppColors.primaryGreen.withValues(alpha: 0.08)
      ..strokeWidth = 1;

    const step = 28.0;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }

    final road = Paint()
      ..color = AppColors.white.withValues(alpha: 0.65)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(size.width * 0.1, size.height * 0.35),
      Offset(size.width * 0.92, size.height * 0.55),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.25, size.height * 0.08),
      Offset(size.width * 0.55, size.height * 0.95),
      road,
    );
    canvas.drawLine(
      Offset(size.width * 0.65, size.height * 0.05),
      Offset(size.width * 0.78, size.height * 0.98),
      road,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
