import 'dart:io';

import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/constants/category_assets.dart';
import '../../models/app_category.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/image_upload_utils.dart';
import '../../models/business.dart';
import '../../state/app_state.dart';
import '../../widgets/ux_helpers.dart';
import '../../services/location_service.dart';
import 'widgets/category_picker_sheet.dart';
import 'widgets/business_hours_section.dart';
import 'widgets/artisan_sub_page_layout.dart';
import 'widgets/location_picker_sheet.dart';

class BusinessFormScreen extends StatefulWidget {
  const BusinessFormScreen({super.key, this.business});

  final Business? business;

  @override
  State<BusinessFormScreen> createState() => _BusinessFormScreenState();
}

class _BusinessFormScreenState extends State<BusinessFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  final _pageCtrl = PageController();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _locationCtrl;
  late final TextEditingController _sectorCtrl;
  late final TextEditingController _streetCtrl;
  late final TextEditingController _addressDescCtrl;
  late final TextEditingController _phoneCtrl;
  late final TextEditingController _descriptionCtrl;

  late String? _categorySlug;
  int _step = 0;
  bool _saving = false;
  File? _coverImage;
  final List<File> _galleryImages = [];
  LatLng? _mapPosition;
  final _hoursDraft = BusinessHoursDraft();

  bool get _isEditing => widget.business != null;

  static const _stepTitles = ['Activité', 'Localisation', 'Horaires', 'Photos'];
  static const _stepCount = 4;

  @override
  void initState() {
    super.initState();
    final b = widget.business;
    _nameCtrl = TextEditingController(text: b?.name ?? '');
    _locationCtrl = TextEditingController(text: b?.location ?? '');
    _sectorCtrl = TextEditingController(text: b?.sector ?? '');
    _streetCtrl = TextEditingController(text: b?.street ?? '');
    _addressDescCtrl = TextEditingController(text: b?.addressDescription ?? '');
    _phoneCtrl = TextEditingController(text: b?.phone ?? '');
    _descriptionCtrl = TextEditingController(text: b?.description ?? '');
    _categorySlug =
        b?.categorySlug.isNotEmpty == true ? b!.categorySlug : null;
    if (b?.latitude != null && b?.longitude != null) {
      _mapPosition = LatLng(b!.latitude!, b.longitude!);
    }
  }

  Future<void> _pickMapLocation() async {
    final picked = await showLocationPickerSheet(
      context,
      initial: _mapPosition ?? LocationService.defaultCenter,
    );
    if (picked == null) return;

    setState(() {
      _mapPosition = picked.position;
      final address = picked.address;
      if (address != null) {
        if (address.district != null && address.district!.isNotEmpty) {
          _locationCtrl.text = address.district!;
        }
        if (address.sector != null && address.sector!.isNotEmpty) {
          _sectorCtrl.text = address.sector!;
        }
        if (address.street != null && address.street!.isNotEmpty) {
          _streetCtrl.text = address.street!;
        }
        if (address.formatted != null && address.formatted!.isNotEmpty) {
          _addressDescCtrl.text = address.formatted!;
        }
      }
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    _nameCtrl.dispose();
    _locationCtrl.dispose();
    _sectorCtrl.dispose();
    _streetCtrl.dispose();
    _addressDescCtrl.dispose();
    _phoneCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  bool _categoryResolved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_categoryResolved) return;
    _categoryResolved = true;
    final b = widget.business;
    if (b == null || (_categorySlug != null && _categorySlug!.isNotEmpty)) {
      return;
    }
    for (final c in _leafCategories(context)) {
      if (c.name == b.category) {
        _categorySlug = c.slug;
        break;
      }
    }
  }

  List<AppCategory> _allCategories(BuildContext context) =>
      context.read<AppState>().categoriesAll;

  List<AppCategory> _leafCategories(BuildContext context) =>
      context.read<AppState>().leafCategories;

  AppCategory? _selectedCategory(BuildContext context) {
    final slug = _categorySlug;
    if (slug == null || slug.isEmpty) return null;
    return CategoryAssets.bySlug(_leafCategories(context), slug);
  }

  Future<void> _pickCover() async {
    final file = await _pickImage();
    if (file != null) setState(() => _coverImage = file);
  }

  Future<void> _pickGallery() async {
    final file = await _pickImage();
    if (file != null) setState(() => _galleryImages.add(file));
  }

  Future<File?> _pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1920,
      imageQuality: 85,
    );
    if (picked == null) return null;
    final file = File(picked.path);
    if (!ImageUploadUtils.isAllowed(file)) {
      if (mounted) {
        AppSnackBar.info(
          context,
          'Format non accepté. Utilisez ${ImageUploadUtils.formatsLabel}.',
        );
      }
      return null;
    }
    return file;
  }

  bool _validateStep(int step) {
    switch (step) {
      case 0:
        return _formKey.currentState?.validate() ?? false;
      case 1:
        if (_mapPosition == null) {
          AppSnackBar.info(
            context,
            'Placez votre commerce sur la carte pour continuer.',
          );
          return false;
        }
        return _formKey.currentState?.validate() ?? false;
      case 2:
      case 3:
        return true;
      default:
        return true;
    }
  }

  void _nextStep() {
    if (!_validateStep(_step)) return;
    if (_step >= _stepCount - 1) {
      _save();
      return;
    }
    setState(() => _step++);
    _pageCtrl.nextPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _prevStep() {
    if (_step == 0) {
      Navigator.pop(context);
      return;
    }
    setState(() => _step--);
    _pageCtrl.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _save() async {
    if (!_validateStep(0)) {
      setState(() => _step = 0);
      _pageCtrl.jumpToPage(0);
      return;
    }

    setState(() => _saving = true);

    final state = context.read<AppState>();
    final selected = _selectedCategory(context);
    if (selected == null) {
      setState(() => _saving = false);
      AppSnackBar.info(context, 'Choisissez une catégorie');
      setState(() => _step = 0);
      _pageCtrl.jumpToPage(0);
      return;
    }

    final business = Business(
      id: widget.business?.id,
      name: _nameCtrl.text.trim(),
      category: selected.name,
      categoryId: selected.id,
      categorySlug: selected.slug,
      location: _locationCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      status: widget.business?.status ?? 'Brouillon',
      isDraft: widget.business?.isDraft ?? true,
      artisanId: widget.business?.artisanId,
      imageUrl: widget.business?.imageUrl ?? '',
      fallbackColor: selected.color,
      fallbackIcon: selected.icon,
      latitude: _mapPosition?.latitude,
      longitude: _mapPosition?.longitude,
      sector: _sectorCtrl.text.trim(),
      street: _streetCtrl.text.trim(),
      addressDescription: _addressDescCtrl.text.trim(),
    );

    String? err;
    if (_isEditing) {
      err = await state.updateBusiness(business);
    } else {
      err = await state.addBusinessFull(
        business: business,
        coverImage: _coverImage,
        galleryImages: List<File>.from(_galleryImages),
        hours: _hoursDraft.openDays.isEmpty
            ? null
            : _hoursDraft.toApiPayload(),
      );
    }

    if (!mounted) return;
    setState(() => _saving = false);

    if (err != null) {
      AppSnackBar.info(context, err);
      return;
    }

    AppSnackBar.success(
      context,
      _isEditing ? 'Commerce mis à jour' : 'Commerce enregistré en brouillon',
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing) return _buildEditForm(context);

    final width = MediaQuery.sizeOf(context).width;

    return ArtisanPushedPageLayout(
      title: 'Ajouter un commerce',
      subtitle: 'Étape ${_step + 1} sur $_stepCount — ${_stepTitles[_step]}',
      scrollable: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.max,
        children: [
          _StepIndicator(current: _step, labels: _stepTitles),
          SizedBox(height: width * 0.04),
          Expanded(
            child: Form(
              key: _formKey,
              child: PageView(
                controller: _pageCtrl,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _StepActivity(
                    nameCtrl: _nameCtrl,
                    descriptionCtrl: _descriptionCtrl,
                    categorySlug: _categorySlug,
                    allCategories: _allCategories(context),
                    onCategoryChanged: (slug) =>
                        setState(() => _categorySlug = slug),
                  ),
                  _StepLocation(
                    locationCtrl: _locationCtrl,
                    sectorCtrl: _sectorCtrl,
                    streetCtrl: _streetCtrl,
                    addressDescCtrl: _addressDescCtrl,
                    phoneCtrl: _phoneCtrl,
                    hasMapPosition: _mapPosition != null,
                    onPickMapLocation: _pickMapLocation,
                  ),
                  _StepHours(
                    hoursDraft: _hoursDraft,
                    onHoursChanged: () => setState(() {}),
                  ),
                  _StepPhotos(
                    coverImage: _coverImage,
                    galleryImages: _galleryImages,
                    onPickCover: _pickCover,
                    onPickGallery: _pickGallery,
                    onRemoveCover: () => setState(() => _coverImage = null),
                    onRemoveGallery: (i) =>
                        setState(() => _galleryImages.removeAt(i)),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(height: width * 0.03),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _saving ? null : _prevStep,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryGreen,
                    side: const BorderSide(color: AppColors.primaryGreen),
                    padding: EdgeInsets.symmetric(vertical: width * 0.035),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(_step == 0 ? 'Annuler' : 'Retour'),
                ),
              ),
              SizedBox(width: width * 0.03),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _saving ? null : _nextStep,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: AppColors.white,
                    padding: EdgeInsets.symmetric(vertical: width * 0.035),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.white,
                          ),
                        )
                      : Text(_step == _stepCount - 1 ? 'Enregistrer' : 'Continuer'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEditForm(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final all = _allCategories(context);
    final selected = _selectedCategory(context);

    return ArtisanPushedPageLayout(
      title: 'Modifier le commerce',
      subtitle: 'Mettez à jour les informations',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FormCard(
              children: [
                _field(
                  controller: _nameCtrl,
                  label: 'Nom du commerce',
                  icon: Iconsax.shop,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Nom requis' : null,
                ),
                SizedBox(height: width * 0.03),
                CategoryPickerField(
                  allCategories: all,
                  selectedSlug: selected?.slug,
                  onChanged: (slug) => setState(() => _categorySlug = slug),
                ),
                SizedBox(height: width * 0.03),
                _field(
                  controller: _locationCtrl,
                  label: 'Quartier / adresse',
                  icon: Iconsax.location,
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Localisation requise'
                      : null,
                ),
                SizedBox(height: width * 0.03),
                _field(
                  controller: _phoneCtrl,
                  label: 'Téléphone',
                  icon: Iconsax.call,
                  keyboard: TextInputType.phone,
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Téléphone requis' : null,
                ),
                SizedBox(height: width * 0.03),
                _field(
                  controller: _descriptionCtrl,
                  label: 'Description de l\'activité',
                  icon: Iconsax.document_text,
                  maxLines: 4,
                  validator: (v) => v == null || v.trim().length < 10
                      ? 'Minimum 10 caractères'
                      : null,
                ),
              ],
            ),
            SizedBox(height: width * 0.04),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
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
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.white,
                        ),
                      )
                    : const Text('Enregistrer'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboard,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      validator: validator,
      decoration: _inputDecoration(label, icon),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: AppColors.primaryGreen),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current, required this.labels});

  final int current;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return Row(
      children: List.generate(labels.length * 2 - 1, (index) {
        if (index.isOdd) {
          final stepIndex = index ~/ 2;
          final done = stepIndex < current;
          return Expanded(
            child: Container(
              height: 2,
              color: done ? AppColors.primaryGreen : AppColors.borderLight,
            ),
          );
        }
        final step = index ~/ 2;
        final active = step <= current;
        return Column(
          children: [
            Container(
              width: width * 0.08,
              height: width * 0.08,
              decoration: BoxDecoration(
                color: active ? AppColors.primaryGreen : AppColors.borderLight,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '${step + 1}',
                style: TextStyle(
                  color: active ? AppColors.white : AppColors.textMuted,
                  fontWeight: FontWeight.w700,
                  fontSize: width * 0.03,
                ),
              ),
            ),
            SizedBox(height: width * 0.012),
            Text(
              labels[step],
              style: TextStyle(
                fontSize: width * 0.026,
                fontWeight: step == current ? FontWeight.w700 : FontWeight.w500,
                color: step == current
                    ? AppColors.primaryGreen
                    : AppColors.textMuted,
              ),
            ),
          ],
        );
      }),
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _StepActivity extends StatelessWidget {
  const _StepActivity({
    required this.nameCtrl,
    required this.descriptionCtrl,
    required this.categorySlug,
    required this.allCategories,
    required this.onCategoryChanged,
  });

  final TextEditingController nameCtrl;
  final TextEditingController descriptionCtrl;
  final String? categorySlug;
  final List<AppCategory> allCategories;
  final ValueChanged<String> onCategoryChanged;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SingleChildScrollView(
      child: _FormCard(
        children: [
          Text(
            'Quel commerce enregistrez-vous ?',
            style: TextStyle(
              fontSize: width * 0.038,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: width * 0.008),
          Text(
            'Nom, activité et description — le strict minimum pour commencer.',
            style: TextStyle(
              fontSize: width * 0.03,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          SizedBox(height: width * 0.03),
          TextFormField(
            controller: nameCtrl,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'Nom du commerce',
              prefixIcon: Icon(Iconsax.shop, color: AppColors.primaryGreen),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Nom requis' : null,
          ),
          SizedBox(height: width * 0.03),
          CategoryPickerField(
            allCategories: allCategories,
            selectedSlug: categorySlug,
            onChanged: onCategoryChanged,
          ),
          SizedBox(height: width * 0.03),
          TextFormField(
            controller: descriptionCtrl,
            maxLines: 3,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Description de l\'activité',
              hintText: 'Ex : Réparation moto, vente de pièces…',
              alignLabelWithHint: true,
              prefixIcon: Icon(Iconsax.document_text, color: AppColors.primaryGreen),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: (v) => v == null || v.trim().length < 10
                ? 'Minimum 10 caractères'
                : null,
          ),
        ],
      ),
    );
  }
}

class _StepLocation extends StatelessWidget {
  const _StepLocation({
    required this.locationCtrl,
    required this.sectorCtrl,
    required this.streetCtrl,
    required this.addressDescCtrl,
    required this.phoneCtrl,
    required this.hasMapPosition,
    required this.onPickMapLocation,
  });

  final TextEditingController locationCtrl;
  final TextEditingController sectorCtrl;
  final TextEditingController streetCtrl;
  final TextEditingController addressDescCtrl;
  final TextEditingController phoneCtrl;
  final bool hasMapPosition;
  final VoidCallback onPickMapLocation;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SingleChildScrollView(
      child: _FormCard(
        children: [
          Text(
            'Où vous trouve-t-on ?',
            style: TextStyle(
              fontSize: width * 0.038,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: width * 0.008),
          Text(
            'La carte permet aux clients de vous localiser facilement.',
            style: TextStyle(
              fontSize: width * 0.03,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          SizedBox(height: width * 0.03),
          FilledButton.icon(
            onPressed: onPickMapLocation,
            icon: Icon(
              hasMapPosition ? Iconsax.tick_circle : Iconsax.map,
              color: AppColors.white,
            ),
            label: Text(
              hasMapPosition
                  ? 'Position enregistrée — modifier'
                  : 'Placer sur la carte *',
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primaryGreen,
              foregroundColor: AppColors.white,
              minimumSize: Size(double.infinity, width * 0.12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          SizedBox(height: width * 0.03),
          TextFormField(
            controller: locationCtrl,
            decoration: const InputDecoration(
              labelText: 'Quartier *',
              prefixIcon: Icon(Iconsax.location, color: AppColors.primaryGreen),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Quartier requis' : null,
          ),
          SizedBox(height: width * 0.03),
          TextFormField(
            controller: phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Téléphone du commerce *',
              prefixIcon: Icon(Iconsax.call, color: AppColors.primaryGreen),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Téléphone requis' : null,
          ),
          SizedBox(height: width * 0.02),
          Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(
                'Détails d\'adresse (optionnel)',
                style: TextStyle(
                  fontSize: width * 0.033,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              children: [
                TextFormField(
                  controller: sectorCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Secteur',
                    prefixIcon: Icon(Iconsax.map, color: AppColors.primaryGreen),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                SizedBox(height: width * 0.02),
                TextFormField(
                  controller: streetCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Rue / repère',
                    prefixIcon: Icon(Iconsax.routing, color: AppColors.primaryGreen),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                SizedBox(height: width * 0.02),
                TextFormField(
                  controller: addressDescCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Complément d\'adresse',
                    prefixIcon: Icon(Iconsax.location_add, color: AppColors.primaryGreen),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                  ),
                ),
                SizedBox(height: width * 0.02),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepHours extends StatelessWidget {
  const _StepHours({
    required this.hoursDraft,
    required this.onHoursChanged,
  });

  final BusinessHoursDraft hoursDraft;
  final VoidCallback onHoursChanged;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SingleChildScrollView(
      child: _FormCard(
        children: [
          Text(
            'Vos horaires',
            style: TextStyle(
              fontSize: width * 0.038,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: width * 0.008),
          Text(
            'Par défaut : lun–sam 8h–18h. Ajustez si besoin, ou continuez tel quel.',
            style: TextStyle(
              fontSize: width * 0.03,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          SizedBox(height: width * 0.03),
          BusinessHoursSection(
            draft: hoursDraft,
            onChanged: onHoursChanged,
          ),
        ],
      ),
    );
  }
}

class _StepPhotos extends StatelessWidget {
  const _StepPhotos({
    required this.coverImage,
    required this.galleryImages,
    required this.onPickCover,
    required this.onPickGallery,
    required this.onRemoveCover,
    required this.onRemoveGallery,
  });

  final File? coverImage;
  final List<File> galleryImages;
  final VoidCallback onPickCover;
  final VoidCallback onPickGallery;
  final VoidCallback onRemoveCover;
  final ValueChanged<int> onRemoveGallery;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Photo principale',
            style: TextStyle(
              fontSize: width * 0.038,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: width * 0.02),
          Text(
            'Cette photo apparaît sur votre fiche et dans les résultats. Formats : ${ImageUploadUtils.formatsLabel}.',
            style: TextStyle(
              fontSize: width * 0.031,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          SizedBox(height: width * 0.03),
          _PhotoTile(
            file: coverImage,
            height: width * 0.45,
            placeholder: 'Ajouter la photo de couverture',
            onTap: onPickCover,
            onRemove: coverImage != null ? onRemoveCover : null,
          ),
          SizedBox(height: width * 0.05),
          Text(
            'Galerie (optionnel)',
            style: TextStyle(
              fontSize: width * 0.038,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: width * 0.02),
          Text(
            'Ajoutez d\'autres photos de vos réalisations ou produits.',
            style: TextStyle(
              fontSize: width * 0.031,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
          SizedBox(height: width * 0.03),
          Wrap(
            spacing: width * 0.025,
            runSpacing: width * 0.025,
            children: [
              ...List.generate(galleryImages.length, (i) {
                return _PhotoTile(
                  file: galleryImages[i],
                  width: width * 0.28,
                  height: width * 0.28,
                  onTap: () {},
                  onRemove: () => onRemoveGallery(i),
                );
              }),
              _AddPhotoButton(onTap: onPickGallery),
            ],
          ),
          SizedBox(height: width * 0.04),
          Text(
            'Votre commerce sera enregistré en brouillon. Publiez-le depuis « Mes commerces ».',
            style: TextStyle(
              fontSize: width * 0.029,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.file,
    required this.onTap,
    this.width,
    this.height,
    this.placeholder,
    this.onRemove,
  });

  final File? file;
  final double? width;
  final double? height;
  final String? placeholder;
  final VoidCallback onTap;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final w = width ?? double.infinity;
    final h = height ?? 160.0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: w == double.infinity ? null : w,
        height: h,
        constraints: w == double.infinity ? BoxConstraints(minHeight: h) : null,
        decoration: BoxDecoration(
          color: AppColors.lightGreen,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.borderLight),
          image: file != null
              ? DecorationImage(
                  image: FileImage(file!),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: file == null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Iconsax.gallery_add, color: AppColors.primaryGreen),
                    if (placeholder != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        placeholder!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              )
            : onRemove != null
                ? Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                      onPressed: onRemove,
                      icon: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  )
                : null,
      ),
    );
  }
}

class _AddPhotoButton extends StatelessWidget {
  const _AddPhotoButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final size = width * 0.28;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.primaryGreen,
            width: 1.5,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Iconsax.add, color: AppColors.primaryGreen),
            SizedBox(height: 4),
            Text(
              'Ajouter',
              style: TextStyle(
                color: AppColors.primaryGreen,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
