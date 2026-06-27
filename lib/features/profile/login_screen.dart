import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../state/app_state.dart';
import '../../widgets/ux_helpers.dart';
import '../client/widgets/client_page_header.dart';
import 'password_reset_screen.dart';
import 'register_screen.dart';
import 'widgets/auth_form_widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.onSuccess});

  final VoidCallback? onSuccess;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocus = FocusNode();

  bool _loading = false;
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _submitLogin() async {
    final phone = _phoneController.text.trim();
    final password = _passwordController.text;
    if (phone.isEmpty || password.isEmpty) {
      setState(() => _error = 'Téléphone et mot de passe requis.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final err = await context.read<AppState>().loginWithCredentials(
          phone: phone,
          password: password,
        );

    if (!mounted) return;
    setState(() => _loading = false);

    if (err != null) {
      setState(() => _error = err);
      return;
    }

    AppHaptics.light();
    widget.onSuccess?.call();
    if (widget.onSuccess == null && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<void> _continueAsGuest() async {
    AppHaptics.light();
    await context.read<AppState>().enterAsGuest();
    if (!mounted) return;
    if (widget.onSuccess != null) {
      widget.onSuccess!();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _openRegister() {
    AppHaptics.light();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RegisterScreen(onSuccess: widget.onSuccess),
      ),
    );
  }

  void _openPasswordReset() {
    AppHaptics.light();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const PasswordResetScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width * 0.065;
    final topRadius = width * 0.07;
    final canPop = Navigator.of(context).canPop();

    return Scaffold(
      backgroundColor: AppColors.screenBg,
      body: Column(
        children: [
          ClientPageHeader(
            title: 'Connexion',
            subtitle: 'Trouvez ou gérez un commerce près de vous',
            showBackButton: canPop,
          ),
          Container(
            height: topRadius,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(topRadius),
                topRight: Radius.circular(topRadius),
              ),
            ),
          ),
          Expanded(
            child: ColoredBox(
              color: AppColors.white,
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
                      'Connectez-vous pour trouver ou gérer\nun commerce proche de vous',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: width * 0.034,
                        height: 1.45,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: width * 0.055),
                    AuthFormCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          AuthField(
                            controller: _phoneController,
                            hint: 'Téléphone',
                            icon: Iconsax.call,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            onSubmitted: (_) => _passwordFocus.requestFocus(),
                          ),
                          SizedBox(height: width * 0.035),
                          AuthField(
                            controller: _passwordController,
                            focusNode: _passwordFocus,
                            hint: 'Mot de passe',
                            icon: Iconsax.lock,
                            obscureText: _obscurePassword,
                            textInputAction: TextInputAction.done,
                            onSubmitted: (_) => _submitLogin(),
                            suffix: IconButton(
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                              icon: Icon(
                                _obscurePassword
                                    ? Iconsax.eye
                                    : Iconsax.eye_slash,
                                color: AppColors.primaryGreen,
                                size: width * 0.052,
                              ),
                            ),
                          ),
                          SizedBox(height: width * 0.02),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed:
                                  _loading ? null : _openPasswordReset,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primaryGreen,
                                padding: EdgeInsets.symmetric(
                                  horizontal: width * 0.02,
                                ),
                              ),
                              child: Text(
                                'Mot de passe oublié ?',
                                style: TextStyle(
                                  fontSize: width * 0.033,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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
                    SizedBox(
                      width: double.infinity,
                      height: width * 0.13,
                      child: FilledButton(
                        onPressed: _loading ? null : _submitLogin,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: AppColors.white,
                          disabledBackgroundColor:
                              AppColors.primaryGreen.withValues(alpha: 0.5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 0,
                        ),
                        child: _loading
                            ? SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.white.withValues(alpha: 0.9),
                                ),
                              )
                            : Text(
                                'Se connecter',
                                style: TextStyle(
                                  fontSize: width * 0.04,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    SizedBox(height: width * 0.03),
                    SizedBox(
                      width: double.infinity,
                      height: width * 0.13,
                      child: OutlinedButton(
                        onPressed: _loading ? null : _openRegister,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primaryGreen,
                          side: const BorderSide(
                            color: AppColors.primaryGreen,
                            width: 1.5,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Text(
                          'Créer un compte',
                          style: TextStyle(
                            fontSize: width * 0.04,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: width * 0.028),
                    TextButton(
                      onPressed: _loading ? null : _continueAsGuest,
                      child: Text(
                        'Continuer sans compte',
                        style: TextStyle(
                          fontSize: width * 0.034,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(height: width * 0.05),
                    Icon(
                      Iconsax.shield_tick,
                      color: AppColors.primaryGreen.withValues(alpha: 0.85),
                      size: width * 0.07,
                    ),
                    SizedBox(height: width * 0.02),
                    Text(
                      'Artisans et citoyens, accédez à votre espace\nen quelques clics.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: width * 0.031,
                        height: 1.45,
                        color: AppColors.textMuted,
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
