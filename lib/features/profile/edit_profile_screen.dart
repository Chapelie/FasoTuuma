import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../state/app_state.dart';
import '../../widgets/app_pushed_page_layout.dart';
import '../../widgets/ux_helpers.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.isArtisan});

  final bool isArtisan;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstnameCtrl;
  late final TextEditingController _lastnameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _locationCtrl;
  late final String _phone;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.isArtisan
        ? context.read<AppState>().artisanProfile
        : context.read<AppState>().clientProfile;
    _firstnameCtrl = TextEditingController(text: profile?.firstname ?? '');
    _lastnameCtrl = TextEditingController(text: profile?.lastname ?? '');
    _emailCtrl = TextEditingController(text: profile?.email ?? '');
    _locationCtrl = TextEditingController(text: profile?.location ?? '');
    _phone = profile?.phone ?? '';
  }

  @override
  void dispose() {
    _firstnameCtrl.dispose();
    _lastnameCtrl.dispose();
    _emailCtrl.dispose();
    _locationCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final state = context.read<AppState>();
    final current =
        widget.isArtisan ? state.artisanProfile : state.clientProfile;
    if (current == null) return;

    final err = await state.updateProfile(
      current.copyWith(
        firstname: _firstnameCtrl.text.trim(),
        lastname: _lastnameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
      ),
    );

    if (!mounted) return;
    setState(() => _saving = false);

    if (err != null) {
      AppSnackBar.info(context, err);
      return;
    }

    AppSnackBar.success(context, 'Profil mis à jour');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return AppPushedPageLayout(
      isArtisan: widget.isArtisan,
      title: 'Modifier mon profil',
      subtitle: 'Informations personnelles',
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CircleAvatar(
                  radius: width * 0.12,
                  backgroundColor: AppColors.lightGreen,
                  child: Icon(
                    Iconsax.profile_circle,
                    color: AppColors.primaryGreen,
                    size: width * 0.12,
                  ),
                ),
              ),
              SizedBox(height: width * 0.05),
              _FormCard(
                children: [
                  _field(
                    controller: _firstnameCtrl,
                    label: 'Prénom',
                    icon: Iconsax.user,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Prénom requis' : null,
                  ),
                  SizedBox(height: width * 0.03),
                  _field(
                    controller: _lastnameCtrl,
                    label: 'Nom',
                    icon: Iconsax.user_tag,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Nom requis' : null,
                  ),
                  SizedBox(height: width * 0.03),
                  _readOnlyField(
                    label: 'Téléphone',
                    value: _phone.isNotEmpty ? _phone : '—',
                    icon: Iconsax.call,
                    hint: 'Identifiant de connexion (non modifiable)',
                  ),
                  SizedBox(height: width * 0.03),
                  _field(
                    controller: _emailCtrl,
                    label: 'E-mail (optionnel)',
                    icon: Iconsax.sms,
                    keyboard: TextInputType.emailAddress,
                    validator: (v) {
                      final value = v?.trim() ?? '';
                      if (value.isEmpty) return null;
                      if (!value.contains('@')) return 'E-mail invalide';
                      return null;
                    },
                  ),
                  SizedBox(height: width * 0.03),
                  _field(
                    controller: _locationCtrl,
                    label: 'Ville / Quartier',
                    icon: Iconsax.location,
                    textCapitalization: TextCapitalization.words,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Indiquez votre quartier'
                        : null,
                  ),
                ],
              ),
              SizedBox(height: width * 0.06),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  foregroundColor: AppColors.white,
                  padding: EdgeInsets.symmetric(vertical: width * 0.038),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _saving
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white.withValues(alpha: 0.9),
                        ),
                      )
                    : const Text('Enregistrer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboard,
    TextCapitalization textCapitalization = TextCapitalization.none,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      textCapitalization: textCapitalization,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primaryGreen),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
        ),
      ),
    );
  }

  Widget _readOnlyField({
    required String label,
    required String value,
    required IconData icon,
    required String hint,
  }) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        helperText: hint,
        prefixIcon: Icon(icon, color: AppColors.textMuted),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        enabled: false,
        filled: true,
        fillColor: AppColors.borderLight.withValues(alpha: 0.25),
      ),
      child: Text(
        value,
        style: const TextStyle(color: AppColors.textPrimary),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Container(
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderLight.withValues(alpha: 0.8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}
