import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../app/gharfix_app.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../data/auth_repository.dart';
import '../domain/user_entity.dart';
import 'customer_signup_screen.dart';
import 'provider_signup_screen.dart';

/// Login Screen with explicit Customer Login vs. Service Provider Login tabs.
/// Uses temporary `@gmail.com` validation via AppState/AuthRepository.
class LoginScreen extends StatefulWidget {
  final AppMode initialMode;
  final String? switchNotice;

  const LoginScreen({
    super.key,
    this.initialMode = AppMode.customer,
    this.switchNotice,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late AppMode _selectedMode;
  late final TextEditingController _emailController;
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedMode = widget.initialMode;
    _emailController = TextEditingController(
      text: _selectedMode == AppMode.customer
          ? 'ahmed@gmail.com'
          : 'kamran.plumber@gmail.com',
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _selectMode(AppMode mode) {
    if (_selectedMode == mode) return;
    setState(() {
      _selectedMode = mode;
      _errorMessage = null;
      if (_emailController.text == 'ahmed@gmail.com' ||
          _emailController.text == 'kamran.plumber@gmail.com') {
        _emailController.text = mode == AppMode.customer
            ? 'ahmed@gmail.com'
            : 'kamran.plumber@gmail.com';
      }
    });
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    final error = await context.read<AppState>().login(
      email: _emailController.text,
      password: _passwordController.text,
      targetMode: _selectedMode,
    );

    if (!mounted) return;

    if (error != null) {
      setState(() => _errorMessage = error);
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

    setState(() => _errorMessage = null);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => MainShell(initialMode: _selectedMode),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isCustomer = _selectedMode == AppMode.customer;

    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, bottomInset + 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Brand Header
              Row(
                children: [
                  Container(
                    width: 44.w,
                    height: 44.w,
                    decoration: BoxDecoration(
                      color: AppColors.primarySoft,
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(color: AppColors.plumberBg),
                    ),
                    child: Icon(
                      Icons.home_repair_service_rounded,
                      size: 22.sp,
                      color: AppColors.primary,
                    ),
                  ),
                  12.wt,
                  const Flexible(child: GharFixBrand(fontSize: 26)),
                ],
              ),
              18.ht,

              // Optional Switch Notice Banner (when redirected from Drawer)
              if (widget.switchNotice != null) ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 10.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.plumberBg),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 16.sp,
                        color: AppColors.primary,
                      ),
                      8.wt,
                      Expanded(
                        child: Text(
                          widget.switchNotice!,
                          style: AppTheme.body(
                            size: 11.5,
                            weight: FontWeight.w500,
                            color: AppColors.cobaltDeep,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                14.ht,
              ],

              Text(
                isCustomer ? 'Customer Login' : 'Service Provider Login',
                style: AppTheme.heading(size: 24),
              ),
              4.ht,
              Text(
                isCustomer
                    ? 'Sign in with your @gmail.com address to book trusted plumbers and electricians.'
                    : 'Sign in with your @gmail.com address to manage incoming client requests.',
                style: AppTheme.body(
                  size: 12,
                  color: AppColors.muted,
                  height: 1.5,
                ),
              ),
              16.ht,

              // 2-Tab Role Selector
              Container(
                padding: EdgeInsets.all(5.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _LoginRoleTab(
                        icon: Icons.home_outlined,
                        label: 'Customer Login',
                        isSelected: isCustomer,
                        onTap: () => _selectMode(AppMode.customer),
                      ),
                    ),
                    6.wt,
                    Expanded(
                      child: _LoginRoleTab(
                        icon: Icons.build_outlined,
                        label: 'Provider Login',
                        isSelected: !isCustomer,
                        onTap: () => _selectMode(AppMode.provider),
                      ),
                    ),
                  ],
                ),
              ),
              16.ht,

              // Login Form Card
              Container(
                padding: EdgeInsets.all(18.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Email Address',
                      style: AppTheme.body(
                        size: 11.5,
                        weight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    6.ht,
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: AppTheme.body(size: 13),
                      onChanged: (_) {
                        if (_errorMessage != null) {
                          setState(() => _errorMessage = null);
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'name@gmail.com',
                        prefixIcon: Icon(
                          Icons.mail_outline_rounded,
                          size: 18.sp,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                    14.ht,

                    Text(
                      'Password',
                      style: AppTheme.body(
                        size: 11.5,
                        weight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    6.ht,
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: AppTheme.body(size: 13),
                      onChanged: (_) {
                        if (_errorMessage != null) {
                          setState(() => _errorMessage = null);
                        }
                      },
                      onSubmitted: (_) => _handleLogin(),
                      decoration: InputDecoration(
                        hintText: 'Enter password',
                        helperText: AuthRepository.passwordHelperText,
                        helperMaxLines: 2,
                        helperStyle: AppTheme.body(
                          size: 10.5,
                          color: AppColors.muted,
                        ),
                        prefixIcon: Icon(
                          Icons.lock_outline_rounded,
                          size: 18.sp,
                          color: AppColors.muted,
                        ),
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
                    ),

                    if (_errorMessage != null) ...[
                      12.ht,
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 9.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.electricianBg,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              size: 16.sp,
                              color: AppColors.electricianText,
                            ),
                            8.wt,
                            Expanded(
                              child: Text(
                                _errorMessage!,
                                style: AppTheme.body(
                                  size: 11.5,
                                  weight: FontWeight.w500,
                                  color: AppColors.electricianText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    18.ht,
                    PrimaryButton(
                      label: isCustomer
                          ? 'Login as Customer'
                          : 'Login as Service Provider',
                      backgroundColor:
                          isCustomer ? AppColors.accent : AppColors.primary,
                      onPressed: _handleLogin,
                    ),
                  ],
                ),
              ),

              // Sign Up Links
              20.ht,
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(14.r),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const CustomerSignupScreen(),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(10.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 8.h,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'New Customer? Create Account',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.body(
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14.sp,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 12, color: AppColors.border),
                    InkWell(
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const ProviderSignupScreen(),
                          ),
                        );
                      },
                      borderRadius: BorderRadius.circular(10.r),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 8.h,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'New Technician? Register as Provider',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.body(
                                  size: 12,
                                  weight: FontWeight.w600,
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 14.sp,
                              color: AppColors.accent,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LoginRoleTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LoginRoleTab({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primary : Colors.transparent,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 11.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15.sp,
                color: isSelected ? Colors.white : AppColors.muted,
              ),
              6.wt,
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTheme.heading(
                    size: 12,
                    weight: isSelected ? FontWeight.w700 : FontWeight.w600,
                    color: isSelected ? Colors.white : AppColors.muted,
                    letterSpacing: -0.1,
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
