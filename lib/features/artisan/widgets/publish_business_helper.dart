import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../state/app_state.dart';
import '../../../widgets/ux_helpers.dart';

/// Publie ou retire un commerce avec écran de chargement et retour visuel.
Future<void> handleBusinessPublishToggle(
  BuildContext context, {
  required AppState state,
  required int businessId,
  required bool isDraft,
  required String name,
  VoidCallback? onPublished,
}) async {
  if (!isDraft) {
    final confirmed = await confirmDialog(
      context,
      title: 'Retirer la publication ?',
      message:
          '« $name » ne sera plus visible par les clients. Vous pourrez le republier à tout moment.',
      confirmLabel: 'Retirer',
      isDestructive: true,
    );
    if (!confirmed) return;
  }

  if (!context.mounted) return;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => Center(
      child: Card(
        margin: const EdgeInsets.all(32),
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.primaryGreen),
              const SizedBox(height: 20),
              Text(
                isDraft ? 'Publication en cours…' : 'Retrait en cours…',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  final err = await state.toggleBusinessPublish(businessId);

  if (context.mounted) {
    Navigator.of(context, rootNavigator: true).pop();
  }

  if (!context.mounted) return;

  if (err != null) {
    AppSnackBar.info(context, err);
    return;
  }

  AppHaptics.light();
  AppSnackBar.success(
    context,
    isDraft
        ? '« $name » est maintenant visible par les clients !'
        : 'Commerce retiré des publications',
  );

  if (isDraft) onPublished?.call();
}
