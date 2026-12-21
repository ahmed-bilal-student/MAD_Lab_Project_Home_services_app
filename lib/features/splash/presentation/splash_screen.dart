import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../app/app_state.dart';
import '../../../app/gharfix_app.dart';
import '../../../core/extensions/responsive_extension.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../auth/presentation/login_screen.dart';
import '../../onboarding/presentation/onboarding_screen.dart';
import '../data/splash_repository.dart';
import '../domain/team_member_entity.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SplashRepository _splashRepository = SplashRepository();
  late final List<TeamMemberEntity> _teamMembers;

  @override
  void initState() {
    super.initState();
    _teamMembers = _splashRepository.getTeamMembers();
    _checkSessionAndNavigate();
  }

  Future<void> _checkSessionAndNavigate() async {
    await _splashRepository.waitSplashDuration();
    if (!mounted) return;

    final hasSeenOnboarding = await _splashRepository.hasSeenOnboarding();
    if (!mounted) return;

    if (!hasSeenOnboarding) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const OnboardingScreen()),
      );
      return;
    }

    final session = await _splashRepository.getValidSession();
    if (!mounted) return;

    if (session != null) {
      final appState = context.read<AppState>();
      await appState.restoreSession(session);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => MainShell(initialMode: appState.activeMode),
        ),
      );
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teamNames = _teamMembers.map((member) => member.name).join('  ·  ');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 28.h),
          child: Column(
            children: [
              const Spacer(),
              // Centered Logo + Wordmark
              Container(
                width: 96.w,
                height: 96.w,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(26.r),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.12),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/icon/app_icon.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: AppColors.primarySoft,
                      child: Icon(
                        Icons.home_repair_service_rounded,
                        size: 46.sp,
                        color: AppColors.primary,
                      ),
                    );
                  },
                ),
              ),
              18.ht,
              const GharFixBrand(fontSize: 30),
              6.ht,
              Text(
                'Trusted Home Repairs',
                textAlign: TextAlign.center,
                style: AppTheme.body(
                  size: 13,
                  weight: FontWeight.w500,
                  color: AppColors.muted,
                ),
              ),
              24.ht,
              SizedBox(
                width: 24.w,
                height: 24.w,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.4,
                  color: AppColors.primary,
                ),
              ),
              const Spacer(),

              // Bottom Credits Block
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(18.r),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Text(
                      'DEVELOPED BY',
                      style: AppTheme.body(
                        size: 10,
                        weight: FontWeight.w700,
                        color: AppColors.muted,
                        letterSpacing: 1.0,
                      ),
                    ),
                    6.ht,
                    Text(
                      teamNames,
                      textAlign: TextAlign.center,
                      style: AppTheme.heading(
                        size: 12.5,
                        weight: FontWeight.w600,
                        color: AppColors.ink,
                        letterSpacing: -0.1,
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
