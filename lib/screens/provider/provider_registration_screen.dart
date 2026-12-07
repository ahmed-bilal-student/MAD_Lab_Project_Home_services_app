import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../data/dummy_data.dart';
import '../../models/app_models.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

/// Screen 03 — Service Provider Registration Screen.
/// Only asks for: Profile Photo, Service Category, Full Name, Email Address,
/// Cell Number, and Shop / Residential Address (no CNIC).
class ProviderRegistrationScreen extends StatefulWidget {
  const ProviderRegistrationScreen({super.key});

  @override
  State<ProviderRegistrationScreen> createState() =>
      _ProviderRegistrationScreenState();
}

class _ProviderRegistrationScreenState
    extends State<ProviderRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  late ServiceCategory _selectedCategory;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  String? _pickedPhotoPath;

  @override
  void initState() {
    super.initState();
    final provider = DummyData.currentProvider;
    _selectedCategory = provider.category;
    _pickedPhotoPath = provider.localPhotoPath;
    _nameController = TextEditingController(text: provider.fullName);
    _emailController = TextEditingController(text: provider.email);
    _phoneController = TextEditingController(text: provider.phone);
    _addressController = TextEditingController(text: provider.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _pickPhotoFromGallery() async {
    try {
      final XFile? file = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;

      setState(() {
        _pickedPhotoPath = file.path;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not open photo gallery. Please check gallery permissions.',
            style: AppTheme.body(size: 12, color: Colors.white),
          ),
          backgroundColor: AppColors.electricianText,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    DummyData.updateProviderProfile(
      category: _selectedCategory,
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      address: _addressController.text,
      localPhotoPath: _pickedPhotoPath,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Provider profile saved as ${_selectedCategory.label}.',
          style: AppTheme.body(size: 12, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );

    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = DummyData.currentProvider;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                children: [
                  SquareIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onTap: () => Navigator.of(context).pop(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Provider Registration',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.heading(
                        size: 16,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  const StatusBadge(
                    label: 'Pro',
                    bgColor: AppColors.electricianBg,
                    textColor: AppColors.electricianText,
                  ),
                ],
              ),

              const SizedBox(height: 18),
              Text(
                'Provider Profile Setup',
                style: AppTheme.body(
                  size: 11,
                  weight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Join as a Specialist',
                style: AppTheme.heading(size: 23),
              ),
              const SizedBox(height: 16),

              // Form Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Dashed Profile Photo Upload Box (opens phone gallery)
                      GestureDetector(
                        onTap: _pickPhotoFromGallery,
                        child: DashedBorderBox(
                          borderColor: const Color(0xFF93C5FD),
                          backgroundColor: AppColors.primarySoft,
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary
                                          .withValues(alpha: 0.15),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: NetworkAvatar(
                                  photoUrl: provider.photoUrl,
                                  localPhotoPath: _pickedPhotoPath,
                                  initials: 'KK',
                                  size: 52,
                                  radius: 10,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _pickedPhotoPath != null
                                          ? 'Change Profile Photo'
                                          : 'Upload Profile Photo',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.body(
                                        size: 12.5,
                                        weight: FontWeight.w700,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _pickedPhotoPath != null
                                          ? 'Gallery photo selected — tap to replace'
                                          : 'Tap to choose portrait from phone gallery',
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTheme.body(
                                        size: 10.5,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.photo_library_outlined,
                                size: 20,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),

                      // Service Category Selector
                      const _FieldLabel('Select Your Service Category'),
                      const SizedBox(height: 6),
                      TradeSelector(
                        selected: _selectedCategory,
                        onChanged: (category) {
                          setState(() => _selectedCategory = category);
                        },
                      ),
                      const SizedBox(height: 13),

                      const _FieldLabel('Full Name'),
                      const SizedBox(height: 5),
                      TextFormField(
                        controller: _nameController,
                        style: AppTheme.body(size: 12.5),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your full name'
                            : null,
                      ),
                      const SizedBox(height: 13),

                      const _FieldLabel('Email Address'),
                      const SizedBox(height: 5),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: AppTheme.body(size: 12.5),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your email address'
                            : null,
                      ),
                      const SizedBox(height: 13),

                      const _FieldLabel('Cell Number'),
                      const SizedBox(height: 5),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: AppTheme.body(size: 12.5),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your cell number'
                            : null,
                      ),
                      const SizedBox(height: 13),

                      const _FieldLabel('Shop / Residential Address'),
                      const SizedBox(height: 5),
                      TextFormField(
                        controller: _addressController,
                        maxLines: 3,
                        style: AppTheme.body(size: 12.5, height: 1.45),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your shop or residential address'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      PrimaryButton(
                        label: 'Submit Provider Profile',
                        backgroundColor: AppColors.primary,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTheme.body(
        size: 11.5,
        weight: FontWeight.w600,
        color: AppColors.ink,
      ),
    );
  }
}
