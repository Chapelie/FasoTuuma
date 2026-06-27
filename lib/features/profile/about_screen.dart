import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../widgets/app_pushed_page_layout.dart';
import '../../widgets/shared_ui.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, this.isArtisan = false});

  final bool isArtisan;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return AppPushedPageLayout(
      isArtisan: isArtisan,
      title: 'À propos',
      subtitle: 'Faso Tuuma',
      child: Column(
        children: [
          const AppLogo(size: 96),
          SizedBox(height: width * 0.04),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                height: 1.2,
              ),
              children: const [
                TextSpan(text: 'Faso ', style: TextStyle(color: AppColors.primaryGreen)),
                TextSpan(text: 'Tuuma', style: TextStyle(color: AppColors.accentYellow)),
              ],
            ),
          ),
          SizedBox(height: width * 0.02),
          Text(
            'Version 1.0.0',
            style: TextStyle(
              fontSize: width * 0.032,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: width * 0.06),
          Text(
            'Faso Tuuma connecte les habitants de Ouagadougou '
            'aux artisans et commerçants de proximité. Trouvez, contactez '
            'et évaluez les professionnels près de chez vous.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: width * 0.034,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          SizedBox(height: width * 0.06),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(width * 0.04),
            decoration: appCardDecoration(radius: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _InfoRow(label: 'Développé pour', value: 'Ouagadougou, Burkina Faso'),
                Divider(height: width * 0.05),
                _InfoRow(label: 'Contact', value: 'contact@fasotuuma.bf'),
                Divider(height: width * 0.05),
                _InfoRow(label: 'Site web', value: 'www.fasotuuma.bf'),
              ],
            ),
          ),
          SizedBox(height: width * 0.05),
          Text(
            '© 2026 Faso Tuuma — Tous droits réservés',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: width * 0.028,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: width * 0.28,
          child: Text(
            label,
            style: TextStyle(
              fontSize: width * 0.031,
              color: AppColors.textMuted,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: width * 0.031,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
