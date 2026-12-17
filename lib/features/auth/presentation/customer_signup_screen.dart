import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../app/gharfix_app.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../data/auth_repository.dart';
import '../domain/user_entity.dart';

/// Customer Registration / Edit Profile Screen with gallery profile photo picker.
class CustomerSignupScreen extends StatefulWidget {
  final bool isEditing;

  const CustomerSignupScreen({super.key, this.isEditing = false});

  @override
  State<CustomerSignupScreen> createState() => _CustomerSignupScreenState();
}

class _CustomerSignupScreenState extends State<CustomerSignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController();
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  String? _pickedPhotoPath;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final customer = context.read<AppState>().currentCustomer;
    _pickedPhotoPath = customer.localPhotoPath;
    _nameController = TextEditingController(text: customer.fullName);
    _emailController = TextEditingController(text: customer.email);
    _phoneController = TextEditingController(text: customer.phone);
    _addressController = TextEditingController(text: customer.address);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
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
      setState(() => _pickedPhotoPath = file.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not open gallery. Please check photo permissions.',
            style: AppTheme.body(size: 12, color: Colors.white),
          ),
          backgroundColor: AppColors.electricianText,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final appState = context.read<AppState>();

    if (widget.isEditing) {
      appState.updateCustomerProfile(
        fullName: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        address: _addressController.text,
        localPhotoPath: _pickedPhotoPath,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Customer profile updated.',
            style: AppTheme.body(size: 12, color: Colors.white),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop(true);
      return;
    }

    final error = await appState.registerCustomer(
      fullName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      phone: _phoneController.text,
      address: _addressController.text,
      localPhotoPath: _pickedPhotoPath,
    );

    if (!mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error,
            style: AppTheme.body(size: 12, color: Colors.white),
          ),
          backgroundColor: AppColors.electricianText,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => const MainShell(initialMode: AppMode.customer),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final customer = context.watch<AppState>().currentCustomer;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, bottomInset + 28.h),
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
                  10.wt,
                  Expanded(
                    child: Text(
                      widget.isEditing
                          ? 'Edit Customer Profile'
                          : 'Customer Sign Up',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.heading(
                        size: 16,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ),
                  8.wt,
                  const StatusBadge(
                    label: 'Customer',
                    bgColor: AppColors.plumberBg,
                    textColor: AppColors.plumberText,
                  ),
                ],
              ),

              18.ht,
              Text(
                widget.isEditing
                    ? 'Update your details'
                    : 'Step 1 of 1 · Quick Setup',
                style: AppTheme.body(
                  size: 11,
                  weight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              4.ht,
              Text(
                widget.isEditing ? 'Account Details' : 'Create User Account',
                style: AppTheme.heading(size: 23),
              ),
              16.ht,

              // Form Card
              Container(
                padding: EdgeInsets.all(16.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Profile Photo Picker Box
                      GestureDetector(
                        onTap: _pickPhotoFromGallery,
                        child: DashedBorderBox(
                          borderColor: const Color(0xFF93C5FD),
                          backgroundColor: AppColors.primarySoft,
                          padding: EdgeInsets.all(12.r),
                          child: Row(
                            children: [
                              ProfileAvatar(
                                photoUrl: customer.photoUrl,
                                localPhotoPath: _pickedPhotoPath,
                                initials: customer.initials,
                                size: 52,
                                radius: 12,
                                showBorder: true,
                              ),
                              12.wt,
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
                                    2.ht,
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
                              8.wt,
                              Icon(
                                Icons.photo_library_outlined,
                                size: 20.sp,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      14.ht,

                      const _FieldLabel('Full Name'),
                      5.ht,
                      TextFormField(
                        controller: _nameController,
                        style: AppTheme.body(size: 12.5),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your full name'
                            : null,
                      ),
                      13.ht,

                      const _FieldLabel('Email Address (@gmail.com)'),
                      5.ht,
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: AppTheme.body(size: 12.5),
                        validator: (v) {
                          final value = (v ?? '').trim().toLowerCase();
                          if (value.isEmpty ||
                              !value.endsWith('@gmail.com') ||
                              value.indexOf('@') <= 0) {
                            return 'Enter a valid @gmail.com email';
                          }
                          return null;
                        },
                      ),

                      if (!widget.isEditing) ...[
                        13.ht,
                        const _FieldLabel('Password'),
                        5.ht,
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: AppTheme.body(size: 12.5),
                          decoration: InputDecoration(
                            hintText: 'Enter password',
                            helperText: AuthRepository.passwordHelperText,
                            helperMaxLines: 2,
                            helperStyle: AppTheme.body(
                              size: 10.5,
                              color: AppColors.muted,
                            ),
                            errorMaxLines: 2,
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(
                                  () => _obscurePassword = !_obscurePassword,
                                );
                              },
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                                size: 18.sp,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                          validator: (v) =>
                              !AuthRepository.isValidPassword((v ?? '').trim())
                                  ? AuthRepository.passwordErrorMessage
                                  : null,
                        ),
                      ],
                      13.ht,

                      const _FieldLabel('Cell Number'),
                      5.ht,
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        style: AppTheme.body(size: 12.5),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your cell number'
                            : null,
                      ),
                      13.ht,

                      const _FieldLabel('Complete Home Address'),
                      5.ht,
                      TextFormField(
                        controller: _addressController,
                        maxLines: 3,
                        style: AppTheme.body(size: 12.5, height: 1.45),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your home address'
                            : null,
                      ),
                      16.ht,

                      PrimaryButton(
                        label: widget.isEditing
                            ? 'Save Customer Profile'
                            : 'Complete Customer Registration',
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ),

              14.ht,
              Text(
                'Your address is shared only with the plumber or electrician when you send a booking request.',
                style: AppTheme.body(
                  size: 11.5,
                  color: AppColors.muted,
                  height: 1.6,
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
