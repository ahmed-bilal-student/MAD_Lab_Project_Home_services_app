import 'package:flutter/material.dart';

/// Simple entity representing a single first-time onboarding slide.
class OnboardingSlideEntity {
  final String title;
  final String subtitle;
  final IconData icon;
  final String badge;

  const OnboardingSlideEntity({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.badge,
  });
}
