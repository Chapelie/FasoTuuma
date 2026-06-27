import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/launch_utils.dart';
import '../../widgets/app_pushed_page_layout.dart';
import '../../widgets/shared_ui.dart';
import '../../widgets/ux_helpers.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key, this.isArtisan = false});

  final bool isArtisan;

  static const _faqs = [
    (
      'Comment trouver un artisan ?',
      'Utilisez la commande vocale (onglet Parler) pour trouver un commerce près de vous. Les résultats viennent de la base locale.',
    ),
    (
      'Comment contacter un artisan ?',
      'Sur chaque fiche, appuyez sur Appeler ou WhatsApp pour le joindre directement.',
    ),
    (
      'Comment devenir artisan sur l\'app ?',
      'Allez dans Profil → Espace artisan pour basculer vers le tableau de bord commerçant.',
    ),
    (
      'Mes données sont-elles sauvegardées ?',
      'Oui, vos favoris et profil sont enregistrés localement sur votre téléphone.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return AppPushedPageLayout(
      isArtisan: isArtisan,
      title: 'Aide & support',
      subtitle: 'FAQ et contact',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(width * 0.04),
            decoration: appCardDecoration(radius: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Questions fréquentes',
                  style: TextStyle(
                    fontSize: width * 0.04,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: width * 0.02),
                ..._faqs.map(
                  (faq) => ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    title: Text(
                      faq.$1,
                      style: TextStyle(
                        fontSize: width * 0.033,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: width * 0.02),
                          child: Text(
                            faq.$2,
                            style: TextStyle(
                              fontSize: width * 0.031,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: width * 0.035),
          Text(
            'Nous contacter',
            style: TextStyle(
              fontSize: width * 0.034,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: width * 0.025),
          _ContactTile(
            icon: Iconsax.call,
            label: 'Appeler le support',
            detail: '+226 25 00 00 00',
            onTap: () => _launch(context, () => launchPhoneCall('22625000000')),
          ),
          SizedBox(height: width * 0.02),
          _ContactTile(
            icon: Iconsax.sms,
            label: 'Envoyer un e-mail',
            detail: 'support@fasotuuma.bf',
            onTap: () => _launch(
              context,
              () => launchEmail(
                'support@fasotuuma.bf',
                subject: 'Support Faso Tuuma',
              ),
            ),
          ),
          SizedBox(height: width * 0.02),
          _ContactTile(
            icon: Iconsax.message,
            label: 'WhatsApp',
            detail: 'Discuter avec notre équipe',
            onTap: () => _launch(
              context,
              () => launchWhatsApp(
                '22670123456',
                message: 'Bonjour, j\'ai besoin d\'aide avec Faso Tuuma.',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _launch(BuildContext context, Future<bool> Function() action) async {
    AppHaptics.light();
    final ok = await action();
    if (!context.mounted) return;
    if (!ok) AppSnackBar.error(context, 'Impossible d\'ouvrir cette application');
  }
}

class _ContactTile extends StatelessWidget {
  const _ContactTile({
    required this.icon,
    required this.label,
    required this.detail,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String detail;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: EdgeInsets.all(width * 0.04),
          decoration: appCardDecoration(radius: 14),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primaryGreen, size: width * 0.055),
              SizedBox(width: width * 0.03),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: width * 0.035,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      detail,
                      style: TextStyle(
                        fontSize: width * 0.028,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Iconsax.arrow_right_3, color: AppColors.textMuted, size: width * 0.042),
            ],
          ),
        ),
      ),
    );
  }
}
