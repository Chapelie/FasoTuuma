import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../state/app_state.dart';
import '../../widgets/shared_ui.dart';
import '../../widgets/ux_helpers.dart';
import '../client/widgets/client_page_header.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, this.onSuccess, this.asArtisan = false});

  final VoidCallback? onSuccess;

  /// Pré-sélectionne le type de compte artisan à l'inscription.
  final bool asArtisan;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstnameController = TextEditingController();
  final _lastnameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _loading = false;
  bool _obscurePassword = true;
  bool _asArtisan = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _asArtisan = widget.asArtisan;
  }

  @override
  void dispose() {
    _firstnameController.dispose();
    _lastnameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final firstname = _firstnameController.text.trim();
    final lastname = _lastnameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if ([firstname, lastname, phone, password].any((v) => v.isEmpty)) {
      setState(() => _error = 'Prénom, nom, téléphone et mot de passe sont requis.');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'Mot de passe : 6 caractères minimum.');
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    final err = await context.read<AppState>().registerWithCredentials(
          firstname: firstname,
          lastname: lastname,
          phone: phone,
          email: email,
          password: password,
          role: _asArtisan ? 'ARTISAN' : 'CLIENT',
        );

    if (!mounted) return;
    setState(() => _loading = false);

    if (err != null) {
      setState(() => _error = err);
      return;
    }

    AppHaptics.light();
    AppSnackBar.success(context, 'Compte créé avec succès !');
    widget.onSuccess?.call();
    if (!mounted) return;
    Navigator.of(context).pop(true);
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width * 0.065;
    final topRadius = width * 0.07;

    return Scaffold(
      backgroundColor: AppColors.screenBg,
      body: Column(
        children: [
          const ClientPageHeader(
            title: 'Inscription',
            subtitle: 'Rejoignez la communauté Faso Tuuma',
            showBackButton: true,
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
                  width * 0.02,
                  horizontal,
                  width * 0.06 + MediaQuery.paddingOf(context).bottom,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(child: AppLogo(size: width * 0.16, zoom: 2.4)),
                    SizedBox(height: width * 0.04),
                    Text(
                      'Créer un compte',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: width * 0.048,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primaryGreen,
                      ),
                    ),
                    SizedBox(height: width * 0.045),
                    _AccountTypeSelector(
                      asArtisan: _asArtisan,
                      onChanged: (v) => setState(() => _asArtisan = v),
                    ),
                    SizedBox(height: width * 0.04),
                    _RegisterField(
                      controller: _firstnameController,
                      hint: 'Prénom',
                      icon: Iconsax.user,
                    ),
                    SizedBox(height: width * 0.03),
                    _RegisterField(
                      controller: _lastnameController,
                      hint: 'Nom',
                      icon: Iconsax.user_tag,
                    ),
                    SizedBox(height: width * 0.03),
                    _RegisterField(
                      controller: _phoneController,
                      hint: 'Téléphone',
                      icon: Iconsax.call,
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: width * 0.03),
                    _RegisterField(
                      controller: _emailController,
                      hint: 'Email (optionnel)',
                      icon: Iconsax.sms,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    SizedBox(height: width * 0.03),
                    _RegisterField(
                      controller: _passwordController,
                      hint: 'Mot de passe',
                      icon: Iconsax.lock,
                      obscureText: _obscurePassword,
                      suffix: IconButton(
                        onPressed: () =>
                            setState(() => _obscurePassword = !_obscurePassword),
                        icon: Icon(
                          _obscurePassword ? Iconsax.eye : Iconsax.eye_slash,
                          color: AppColors.primaryGreen,
                        ),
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
                        ),
                      ),
                    ],
                    SizedBox(height: width * 0.05),
                    SizedBox(
                      height: width * 0.13,
                      child: FilledButton(
                        onPressed: _loading ? null : _submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primaryGreen,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.white,
                                ),
                              )
                            : Text(
                                _asArtisan
                                    ? 'Créer mon compte artisan'
                                    : 'Créer mon compte',
                                style: TextStyle(
                                  fontSize: width * 0.04,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                      ),
                    ),
                    SizedBox(height: width * 0.025),
                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      LoginScreen(onSuccess: widget.onSuccess),
                                ),
                              ),
                      child: Text(
                        'Déjà un compte ? Se connecter',
                        style: TextStyle(
                          fontSize: width * 0.034,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryGreen,
                        ),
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

class _AccountTypeSelector extends StatelessWidget {
  const _AccountTypeSelector({
    required this.asArtisan,
    required this.onChanged,
  });

  final bool asArtisan;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Type de compte',
          style: TextStyle(
            fontSize: width * 0.034,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: width * 0.02),
        Row(
          children: [
            Expanded(
              child: _TypeChip(
                label: 'Client',
                icon: Iconsax.user,
                selected: !asArtisan,
                onTap: () => onChanged(false),
              ),
            ),
            SizedBox(width: width * 0.03),
            Expanded(
              child: _TypeChip(
                label: 'Artisan',
                icon: Iconsax.shop,
                selected: asArtisan,
                onTap: () => onChanged(true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: width * 0.028),
        decoration: BoxDecoration(
          color: selected ? AppColors.lightGreen : AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? AppColors.primaryGreen : AppColors.borderLight,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: width * 0.045,
              color: selected ? AppColors.primaryGreen : AppColors.textMuted,
            ),
            SizedBox(width: width * 0.02),
            Text(
              label,
              style: TextStyle(
                fontSize: width * 0.034,
                fontWeight: FontWeight.w600,
                color: selected ? AppColors.primaryGreen : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RegisterField extends StatelessWidget {
  const _RegisterField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.obscureText = false,
    this.keyboardType,
    this.suffix,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final Widget? suffix;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final iconBox = width * 0.11;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      padding: EdgeInsets.symmetric(horizontal: width * 0.025),
      child: Row(
        children: [
          Container(
            width: iconBox,
            height: iconBox,
            margin: EdgeInsets.symmetric(vertical: width * 0.015),
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryGreen, size: width * 0.05),
          ),
          SizedBox(width: width * 0.03),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscureText,
              keyboardType: keyboardType,
              decoration: InputDecoration(
                hintText: hint,
                border: InputBorder.none,
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: width * 0.036),
              ),
            ),
          ),
          if (suffix != null) suffix!,
        ],
      ),
    );
  }
}
