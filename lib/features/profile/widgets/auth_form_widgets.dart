import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/shared_ui.dart';
import '../../client/widgets/client_page_header.dart';

/// Layout commun des écrans auth (connexion, inscription, reset OTP).
class AuthScreenLayout extends StatelessWidget {
  const AuthScreenLayout({
    super.key,
    required this.headerTitle,
    required this.headerSubtitle,
    required this.child,
    this.showBackButton = true,
  });

  final String headerTitle;
  final String headerSubtitle;
  final Widget child;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final topRadius = width * 0.07;

    return Scaffold(
      backgroundColor: AppColors.screenBg,
      body: Column(
        children: [
          ClientPageHeader(
            title: headerTitle,
            subtitle: headerSubtitle,
            showBackButton: showBackButton,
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
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

/// Logo dans un carré blanc arrondi — chevauche le header.
class AuthLogoBadge extends StatelessWidget {
  const AuthLogoBadge({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Center(
        child: AppLogo(size: size * 0.62, zoom: 2.4),
      ),
    );
  }
}

/// Titre marque (Faso vert + Tuuma orange).
class AuthBrandTitle extends StatelessWidget {
  const AuthBrandTitle({super.key, required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          height: 1.15,
        ),
        children: const [
          TextSpan(
            text: 'Faso ',
            style: TextStyle(color: AppColors.primaryGreen),
          ),
          TextSpan(
            text: 'Tuuma',
            style: TextStyle(color: AppColors.accentOrange),
          ),
        ],
      ),
    );
  }
}

class AuthFormCard extends StatelessWidget {
  const AuthFormCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Container(
      padding: EdgeInsets.all(width * 0.045),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.focusNode,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onSubmitted,
    this.suffix,
    this.maxLength,
    this.textAlign,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final FocusNode? focusNode;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Widget? suffix;
  final int? maxLength;
  final TextAlign? textAlign;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final iconBox = width * 0.11;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.025,
        vertical: width * 0.008,
      ),
      child: Row(
        children: [
          Container(
            width: iconBox,
            height: iconBox,
            decoration: BoxDecoration(
              color: AppColors.lightGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: AppColors.primaryGreen,
              size: width * 0.052,
            ),
          ),
          SizedBox(width: width * 0.03),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              obscureText: obscureText,
              keyboardType: keyboardType,
              textInputAction: textInputAction,
              onSubmitted: onSubmitted,
              maxLength: maxLength,
              textAlign: textAlign ?? TextAlign.start,
              inputFormatters: inputFormatters,
              style: TextStyle(
                fontSize: width * 0.038,
                color: AppColors.textPrimary,
                letterSpacing: maxLength != null ? 6 : 0,
              ),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: TextStyle(
                  fontSize: width * 0.036,
                  color: AppColors.textMuted,
                ),
                border: InputBorder.none,
                isDense: true,
                counterText: '',
                contentPadding: EdgeInsets.symmetric(vertical: width * 0.028),
              ),
            ),
          ),
          if (suffix != null) suffix!,
        ],
      ),
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SizedBox(
      width: double.infinity,
      height: width * 0.13,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.primaryGreen.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: loading
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppColors.white.withValues(alpha: 0.9),
                ),
              )
            : Text(
                label,
                style: TextStyle(
                  fontSize: width * 0.04,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}

/// Indicateur d'étapes (1 → 2) pour le flux OTP.
class AuthStepIndicator extends StatelessWidget {
  const AuthStepIndicator({
    super.key,
    required this.currentStep,
    required this.labels,
  });

  final int currentStep;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Row(
      children: List.generate(labels.length, (index) {
        final active = index <= currentStep;
        final isLast = index == labels.length - 1;

        return Expanded(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Container(
                      width: width * 0.08,
                      height: width * 0.08,
                      decoration: BoxDecoration(
                        color: active
                            ? AppColors.primaryGreen
                            : AppColors.borderLight,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: active
                                ? AppColors.white
                                : AppColors.textMuted,
                            fontWeight: FontWeight.w700,
                            fontSize: width * 0.032,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: width * 0.015),
                    Text(
                      labels[index],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: width * 0.028,
                        fontWeight:
                            index == currentStep ? FontWeight.w700 : FontWeight.w500,
                        color: index == currentStep
                            ? AppColors.primaryGreen
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Padding(
                  padding: EdgeInsets.only(bottom: width * 0.05),
                  child: Container(
                    width: width * 0.06,
                    height: 2,
                    color: index < currentStep
                        ? AppColors.primaryGreen
                        : AppColors.borderLight,
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}
