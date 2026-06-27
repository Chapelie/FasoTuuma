import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../state/app_state.dart';
import '../../widgets/ux_helpers.dart';
import 'widgets/auth_form_widgets.dart';

enum _ResetStep { phone, otp }

class PasswordResetScreen extends StatefulWidget {
  const PasswordResetScreen({super.key});

  @override
  State<PasswordResetScreen> createState() => _PasswordResetScreenState();
}

class _PasswordResetScreenState extends State<PasswordResetScreen> {
  static const _resendCooldownSeconds = 60;

  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  _ResetStep _step = _ResetStep.phone;
  bool _loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  String? _error;
  int _resendSeconds = 0;
  Timer? _resendTimer;

  @override
  void dispose() {
    _phoneController.dispose();
    _codeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = _resendCooldownSeconds);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds <= 1) {
        timer.cancel();
        setState(() => _resendSeconds = 0);
      } else {
        setState(() => _resendSeconds -= 1);
      }
    });
  }

  Future<void> _requestOtp({bool resend = false}) async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      setState(() => _error = 'Entrez votre numéro de téléphone.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final err =
        await context.read<AppState>().requestPasswordReset(phone: phone);

    if (!mounted) return;
    setState(() => _loading = false);

    if (err != null) {
      setState(() => _error = err);
      return;
    }

    AppHaptics.light();
    _startResendCooldown();
    if (!resend) {
      setState(() => _step = _ResetStep.otp);
    } else {
      AppSnackBar.success(context, 'Nouveau code envoyé par SMS.');
    }
  }

  Future<void> _confirmReset() async {
    final phone = _phoneController.text.trim();
    final code = _codeController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (code.length != 6) {
      setState(() => _error = 'Le code OTP doit comporter 6 chiffres.');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'Mot de passe : 6 caractères minimum.');
      return;
    }
    if (password != confirm) {
      setState(() => _error = 'Les mots de passe ne correspondent pas.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final err = await context.read<AppState>().confirmPasswordReset(
          phone: phone,
          code: code,
          newPassword: password,
        );

    if (!mounted) return;
    setState(() => _loading = false);

    if (err != null) {
      setState(() => _error = err);
      return;
    }

    AppHaptics.light();
    AppSnackBar.success(context, 'Mot de passe mis à jour. Connectez-vous.');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width * 0.065;

    return AuthScreenLayout(
      headerTitle: 'Mot de passe oublié',
      headerSubtitle: 'Réinitialisation par SMS',
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          horizontal,
          0,
          horizontal,
          width * 0.06 + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          children: [
            Transform.translate(
              offset: Offset(0, -width * 0.07),
              child: AuthLogoBadge(size: width * 0.22),
            ),
            SizedBox(height: width * 0.01),
            const AuthBrandTitle(fontSize: 26),
            SizedBox(height: width * 0.025),
            Text(
              _step == _ResetStep.phone
                  ? 'Entrez le numéro utilisé\nlors de votre inscription'
                  : 'Saisissez le code reçu par SMS\net choisissez un nouveau mot de passe',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: width * 0.034,
                height: 1.45,
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: width * 0.045),
            AuthStepIndicator(
              currentStep: _step == _ResetStep.phone ? 0 : 1,
              labels: const ['Téléphone', 'Code OTP'],
            ),
            SizedBox(height: width * 0.045),
            AuthFormCard(
              child: _step == _ResetStep.phone
                  ? _buildPhoneStep(width)
                  : _buildOtpStep(width),
            ),
            if (_error != null) ...[
              SizedBox(height: width * 0.03),
              Text(
                _error!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: width * 0.032,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            SizedBox(height: width * 0.05),
            AuthPrimaryButton(
              label: _step == _ResetStep.phone
                  ? 'Envoyer le code'
                  : 'Réinitialiser',
              loading: _loading,
              onPressed:
                  _step == _ResetStep.phone ? () => _requestOtp() : _confirmReset,
            ),
            if (_step == _ResetStep.otp) ...[
              SizedBox(height: width * 0.025),
              TextButton(
                onPressed: _loading || _resendSeconds > 0
                    ? null
                    : () => _requestOtp(resend: true),
                child: Text(
                  _resendSeconds > 0
                      ? 'Renvoyer le code (${_resendSeconds}s)'
                      : 'Renvoyer le code',
                  style: TextStyle(
                    fontSize: width * 0.034,
                    fontWeight: FontWeight.w600,
                    color: _resendSeconds > 0
                        ? AppColors.textMuted
                        : AppColors.primaryGreen,
                  ),
                ),
              ),
              TextButton(
                onPressed: _loading
                    ? null
                    : () => setState(() {
                          _step = _ResetStep.phone;
                          _codeController.clear();
                          _error = null;
                        }),
                child: Text(
                  'Modifier le numéro',
                  style: TextStyle(
                    fontSize: width * 0.033,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
            SizedBox(height: width * 0.04),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Iconsax.shield_tick,
                  color: AppColors.primaryGreen.withValues(alpha: 0.85),
                  size: width * 0.05,
                ),
                SizedBox(width: width * 0.02),
                Flexible(
                  child: Text(
                    'Code valide 15 minutes. Ne le partagez avec personne.',
                    style: TextStyle(
                      fontSize: width * 0.03,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneStep(double width) {
    return AuthField(
      controller: _phoneController,
      hint: 'Téléphone (ex. 70 12 34 56)',
      icon: Iconsax.call,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _requestOtp(),
    );
  }

  Widget _buildOtpStep(double width) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Envoyé au ${_phoneController.text.trim()}',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: width * 0.032,
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
        SizedBox(height: width * 0.035),
        AuthField(
          controller: _codeController,
          hint: '000000',
          icon: Iconsax.password_check,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        ),
        SizedBox(height: width * 0.035),
        AuthField(
          controller: _passwordController,
          hint: 'Nouveau mot de passe',
          icon: Iconsax.lock,
          obscureText: _obscurePassword,
          suffix: IconButton(
            onPressed: () =>
                setState(() => _obscurePassword = !_obscurePassword),
            icon: Icon(
              _obscurePassword ? Iconsax.eye : Iconsax.eye_slash,
              color: AppColors.primaryGreen,
              size: width * 0.052,
            ),
          ),
        ),
        SizedBox(height: width * 0.035),
        AuthField(
          controller: _confirmPasswordController,
          hint: 'Confirmer le mot de passe',
          icon: Iconsax.lock_1,
          obscureText: _obscureConfirm,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _confirmReset(),
          suffix: IconButton(
            onPressed: () =>
                setState(() => _obscureConfirm = !_obscureConfirm),
            icon: Icon(
              _obscureConfirm ? Iconsax.eye : Iconsax.eye_slash,
              color: AppColors.primaryGreen,
              size: width * 0.052,
            ),
          ),
        ),
      ],
    );
  }
}
