import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import 'package:doni/core/auth/auth_guard.dart';
import 'package:doni/core/theme/app_colors.dart';
import 'package:doni/models/artisan.dart';
import 'package:doni/state/app_state.dart';
import 'package:doni/widgets/shared_ui.dart';
import 'package:doni/widgets/ux_helpers.dart';

Future<void> showLeaveReviewSheet(
  BuildContext context, {
  required Artisan artisan,
}) async {
  if (artisan.id == null) return;

  final state = context.read<AppState>();
  if (!state.isLoggedIn) {
    final ok = await AuthGuard.requireLogin(context);
    if (!ok || !context.mounted) return;
  }

  if (!context.mounted) return;
  if (context.read<AppState>().hasReviewedArtisan(artisan.id!)) {
    AppSnackBar.info(context, 'Vous avez déjà laissé un avis pour ce commerce.');
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) => _LeaveReviewSheet(artisan: artisan),
  );
}

class _LeaveReviewSheet extends StatefulWidget {
  const _LeaveReviewSheet({required this.artisan});

  final Artisan artisan;

  @override
  State<_LeaveReviewSheet> createState() => _LeaveReviewSheetState();
}

class _LeaveReviewSheetState extends State<_LeaveReviewSheet> {
  final _formKey = GlobalKey<FormState>();
  final _commentCtrl = TextEditingController();
  int _rating = 5;
  bool _submitting = false;

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;
    setState(() => _submitting = true);

    final err = await context.read<AppState>().submitReview(
          artisan: widget.artisan,
          rating: _rating.toDouble(),
          comment: _commentCtrl.text.trim(),
        );

    if (!mounted) return;

    if (err != null) {
      setState(() => _submitting = false);
      AppSnackBar.info(context, err);
      return;
    }

    Navigator.pop(context);
    AppSnackBar.success(
      context,
      'Merci ! Votre avis sera visible après validation.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        width * 0.06,
        width * 0.04,
        width * 0.06,
        bottomInset + width * 0.06,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: width * 0.12,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.borderLight,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            SizedBox(height: width * 0.04),
            Text(
              'Laisser un avis',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: width * 0.045,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: width * 0.01),
            Text(
              widget.artisan.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: width * 0.034,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: width * 0.04),
            AbsorbPointer(
              absorbing: _submitting,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InteractiveStarRating(
                    rating: _rating,
                    onChanged: (v) {
                      AppHaptics.selection();
                      setState(() => _rating = v);
                    },
                  ),
                  SizedBox(height: width * 0.03),
                  TextFormField(
                    controller: _commentCtrl,
                    maxLines: 4,
                    validator: (v) {
                      if (v == null || v.trim().length < 10) {
                        return 'Décrivez votre expérience (10 caractères min.)';
                      }
                      return null;
                    },
                    decoration: InputDecoration(
                      labelText: 'Votre commentaire',
                      hintText: 'Qualité du service, délais, accueil…',
                      prefixIcon: Icon(
                        Iconsax.message_text,
                        color: AppColors.primaryGreen,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: AppColors.primaryGreen,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: width * 0.05),
            FilledButton(
              onPressed: _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primaryGreen,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: AppColors.primaryGreen,
                disabledForegroundColor: AppColors.white,
                padding: EdgeInsets.symmetric(vertical: width * 0.038),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _submitting
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.white.withValues(alpha: 0.9),
                      ),
                    )
                  : const Text('Publier mon avis'),
            ),
          ],
        ),
      ),
    );
  }
}
