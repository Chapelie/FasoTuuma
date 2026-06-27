import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/shared_ui.dart';

/// Carte flottante : Bonjour + bouton Ajouter un commerce.
class WelcomeCard extends StatelessWidget {
  const WelcomeCard({
    super.key,
    this.onAddBusiness,
    this.userFirstName,
    this.businessCount = 0,
  });

  final VoidCallback? onAddBusiness;
  final String? userFirstName;
  final int businessCount;

  String get _greeting {
    final name = userFirstName?.trim();
    if (name != null && name.isNotEmpty) {
      return 'Bonjour $name';
    }
    return 'Bonjour';
  }

  String get _subtitle {
    if (businessCount <= 0) {
      return 'Ajoutez votre premier commerce pour être visible.';
    }
    if (businessCount == 1) {
      return 'Vous gérez 1 commerce sur Faso Tuuma.';
    }
    return 'Vous gérez $businessCount commerces sur Faso Tuuma.';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Container(
      decoration: appCardDecoration(radius: 16).copyWith(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              width * 0.04,
              width * 0.05,
              width * 0.04,
              width * 0.036,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShopIllustration(size: width * 0.12),
                SizedBox(width: width * 0.03),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _greeting,
                        style: TextStyle(
                          fontSize: width * 0.042,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: width * 0.012),
                      Text(
                        _subtitle,
                        style: TextStyle(
                          fontSize: width * 0.031,
                          color: AppColors.textSecondary,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                _ChartIllustration(size: width * 0.13),
              ],
            ),
          ),
          Material(
            color: AppColors.primaryGreen,
            child: InkWell(
              onTap: onAddBusiness,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: width * 0.036),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: width * 0.065,
                      height: width * 0.065,
                      decoration: const BoxDecoration(
                        color: AppColors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.add,
                        color: AppColors.primaryGreen,
                        size: width * 0.042,
                      ),
                    ),
                    SizedBox(width: width * 0.025),
                    Text(
                      'Ajouter un commerce',
                      style: TextStyle(
                        fontSize: width * 0.036,
                        fontWeight: FontWeight.w600,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShopIllustration extends StatelessWidget {
  const _ShopIllustration({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            width: size * 0.85,
            height: size * 0.55,
            decoration: BoxDecoration(
              color: AppColors.accentYellow,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Container(
            width: size,
            height: size * 0.35,
            decoration: const BoxDecoration(
              color: AppColors.primaryGreen,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(6),
                topRight: Radius.circular(6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartIllustration extends StatelessWidget {
  const _ChartIllustration({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 0.85,
      child: CustomPaint(painter: _ChartPainter()),
    );
  }
}

class _ChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final barPaint = Paint()
      ..color = AppColors.primaryGreen.withValues(alpha: 0.25);
    final linePaint = Paint()
      ..color = AppColors.primaryGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    final barWidth = size.width * 0.17;
    final heights = [0.35, 0.6, 0.45, 0.75];
    for (var i = 0; i < heights.length; i++) {
      final h = size.height * heights[i];
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(i * (barWidth + 3), size.height - h, barWidth, h),
          const Radius.circular(2),
        ),
        barPaint,
      );
    }

    final path = Path()
      ..moveTo(0, size.height * 0.55)
      ..lineTo(size.width * 0.28, size.height * 0.3)
      ..lineTo(size.width * 0.55, size.height * 0.45)
      ..lineTo(size.width, size.height * 0.12);
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
