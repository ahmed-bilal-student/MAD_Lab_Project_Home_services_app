import 'package:flutter/material.dart';

import '../../../core/services/session_service.dart';
import '../domain/onboarding_entity.dart';

/// Provides the 3 GharFix onboarding slides and persists completion status.
class OnboardingRepository {
  List<OnboardingSlideEntity> getSlides() {
    return const [
      OnboardingSlideEntity(
        title: 'Verified Home Repairs',
        subtitle:
            'Connect with skilled plumbers and electricians near your home in minutes.',
        icon: Icons.home_repair_service_rounded,
        badge: 'TRUSTED PROS',
      ),
      OnboardingSlideEntity(
        title: 'Privacy-First Contact',
        subtitle:
            'Your technician\'s phone number stays protected and unlocks automatically once your request is accepted.',
        icon: Icons.verified_user_rounded,
        badge: 'SAFE & PRIVATE',
      ),
      OnboardingSlideEntity(
        title: 'One Unified App',
        subtitle:
            'Book trusted repairs as a Customer or manage incoming client jobs as a Service Provider.',
        icon: Icons.swap_horiz_rounded,
        badge: 'DUAL MODE',
      ),
    ];
  }

  Future<void> completeOnboarding() async {
    await SessionService.markOnboardingSeen();
  }
}
