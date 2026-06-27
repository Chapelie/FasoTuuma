import 'package:flutter/material.dart';

/// Icône WhatsApp stylisée pour les boutons de contact.
class WhatsAppIcon extends StatelessWidget {
  const WhatsAppIcon({
    super.key,
    required this.size,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _WhatsAppIconPainter(color: color),
    );
  }
}

class _WhatsAppIconPainter extends CustomPainter {
  _WhatsAppIconPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.46, paint);

    final bubblePaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(w * 0.46, h * 0.44), w * 0.28, bubblePaint);

    final phonePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.06
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      Offset(w * 0.36, h * 0.38),
      Offset(w * 0.52, h * 0.54),
      phonePaint,
    );
    canvas.drawLine(
      Offset(w * 0.52, h * 0.54),
      Offset(w * 0.62, h * 0.32),
      phonePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _WhatsAppIconPainter oldDelegate) =>
      oldDelegate.color != color;
}
