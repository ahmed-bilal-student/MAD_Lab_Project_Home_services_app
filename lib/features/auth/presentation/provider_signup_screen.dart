import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../app/gharfix_app.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../data/auth_repository.dart';
import '../domain/user_entity.dart';

/// Service Provider Registration / Edit Profile Screen.
/// Includes Plumber/Electrician toggle. NO CNIC field.
class ProviderSignupScreen extends StatefulWidget {
  final bool isEditing;

  const ProviderSignupScreen({super.key, this.isEditing = false});

  @override
  State<ProviderSignupScreen> createState() => _ProviderSignupScreenState();
}

class _ProviderSignupScreenState extends State<ProviderSignupScreen> {
  final _formKey = GlobalKey<FormState>();

  late ServiceCategory _selectedCategory;
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController();
  late final TextEditingController _phoneController;
  late final TextEditingController _addressController;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final provider = context.read<AppState>().currentProvider;
    _selectedCategory = widget.isEditing
        ? provider.category
        : ServiceCategory.plumber;
    _nameController = TextEditingController(
      text: widget.isEditing ? provider.fullName : '',
    );
    _emailController = TextEditingController(
      text: widget.isEditing ? provider.email : '',
    );
    _phoneController = TextEditingController(
      text: widget.isEditing ? provider.phone : '',
    );
    _addressController = TextEditingController(
      text: widget.isEditing ? provider.address : '',
    );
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

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final appState = context.read<AppState>();

    if (widget.isEditing) {
      await appState.updateProviderProfile(
        category: _selectedCategory,
        fullName: _nameController.text,
        email: _emailController.text,
        phone: _phoneController.text,
        address: _addressController.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Provider profile updated as ${_selectedCategory.label}.',
            style: AppTheme.body(size: 12, color: Colors.white),
          ),
          backgroundColor: AppColors.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop(true);
      return;
    }

    final error = await appState.registerProvider(
      category: _selectedCategory,
      fullName: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      phone: _phoneController.text,
      address: _addressController.text,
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
        builder: (_) => const MainShell(initialMode: AppMode.provider),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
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
                          ? 'Edit Provider Profile'
                          : 'Provider Registration',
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
                    label: 'Pro',
                    bgColor: AppColors.electricianBg,
                    textColor: AppColors.electricianText,
                  ),
                ],
              ),

              18.ht,
              Text(
                'Provider Profile Setup',
                style: AppTheme.body(
                  size: 11,
                  weight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              4.ht,
              Text(
                widget.isEditing ? 'Update Specialist Info' : 'Join as a Specialist',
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
                      // Service Category Toggle
                      const _FieldLabel('Select Your Service Category'),
                      6.ht,
                      TradeSelector(
                        selected: _selectedCategory,
                        onChanged: (category) {
                          setState(() => _selectedCategory = category);
                        },
                      ),
                      13.ht,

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
                        decoration: InputDecoration(
                          hintText: '03211112222 or +92 3211112222',
                          helperText: AuthRepository.phoneHelperText,
                          helperStyle: AppTheme.body(
                            size: 10.5,
                            color: AppColors.muted,
                          ),
                          errorMaxLines: 2,
                        ),
                        validator: (v) {
                          final value = (v ?? '').trim();
                          if (value.isEmpty) {
                            return 'Please enter your cell number';
                          }
                          if (!AuthRepository.isValidPakistanPhone(value)) {
                            return AuthRepository.phoneErrorMessage;
                          }
                          return null;
                        },
                      ),
                      13.ht,

                      const _FieldLabel('Shop / Residential Address'),
                      5.ht,
                      TextFormField(
                        controller: _addressController,
                        maxLines: 3,
                        style: AppTheme.body(size: 12.5, height: 1.45),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter your shop or residential address'
                            : null,
                      ),
                      16.ht,

                      PrimaryButton(
                        label: widget.isEditing
                            ? 'Save Provider Profile'
                            : 'Submit Provider Profile',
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
