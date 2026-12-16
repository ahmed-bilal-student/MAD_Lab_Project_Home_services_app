import 'package:flutter/material.dart';

import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../auth/presentation/login_screen.dart';
import '../data/onboarding_repository.dart';
import '../domain/onboarding_entity.dart';

/// 3-page first-time Onboarding screen with Skip, animated dot indicators,
/// and a Tangerine Next / Get Started button.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final OnboardingRepository _repository = OnboardingRepository();
  final PageController _pageController = PageController();
  late final List<OnboardingSlideEntity> _slides;

  int _currentIndex = 0;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _slides = _repository.getSlides();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _isLastPage => _currentIndex == _slides.length - 1;

  Future<void> _completeAndGoToLogin() async {
    if (_isNavigating) return;
    _isNavigating = true;

    await _repository.completeOnboarding();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  void _handleNext() {
    if (_isLastPage) {
      _completeAndGoToLogin();
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
          child: Column(
            children: [
              // Top Bar: Brand + Skip Button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(child: GharFixBrand(fontSize: 22)),
                  TextButton(
                    onPressed: _completeAndGoToLogin,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.muted,
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 8.h,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                    ),
                    child: Text(
                      'Skip',
                      style: AppTheme.heading(
                        size: 13,
                        weight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
                ],
              ),

              // Slides PageView
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return _OnboardingSlideCard(slide: _slides[index]);
                  },
                ),
              ),

              16.ht,

              // Animated Page Indicator Dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final isActive = index == _currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeInOut,
                    margin: EdgeInsets.symmetric(horizontal: 4.w),
                    width: isActive ? 26.w : 8.w,
                    height: 8.h,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.primary : AppColors.border,
                      borderRadius: BorderRadius.circular(99.r),
                    ),
                  );
                }),
              ),

              22.ht,

              // Bottom Tangerine CTA Button
              PrimaryButton(
                label: _isLastPage ? 'Get Started' : 'Next',
                backgroundColor: AppColors.accent,
                minHeight: 50,
                onPressed: _handleNext,
              ),

              8.ht,
            ],
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlideCard extends StatelessWidget {
  final OnboardingSlideEntity slide;

  const _OnboardingSlideCard({required this.slide});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Vector Icon Showcase Container
                Container(
                  width: 176.w,
                  height: 176.w,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(36.r),
                    border: Border.all(color: AppColors.border),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.10),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Container(
                      width: 108.w,
                      height: 108.w,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(28.r),
                        border: Border.all(color: AppColors.plumberBg),
                      ),
                      child: Icon(
                        slide.icon,
                        size: 54.sp,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),

                26.ht,

                // Badge Pill
                StatusBadge(
                  label: slide.badge,
                  bgColor: AppColors.accentSoft,
                  textColor: AppColors.accent,
                ),

                14.ht,

                // Title
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12.w),
                  child: Text(
                    slide.title,
                    textAlign: TextAlign.center,
                    style: AppTheme.heading(
                      size: 24,
                      weight: FontWeight.w700,
                      color: AppColors.ink,
                      height: 1.25,
                    ),
                  ),
                ),

                12.ht,

                // Subtitle
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  child: Text(
                    slide.subtitle,
                    textAlign: TextAlign.center,
                    style: AppTheme.body(
                      size: 13.5,
                      color: AppColors.muted,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
