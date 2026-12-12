import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../extensions/responsive_extension.dart';

class AppColors {
  // Core Backgrounds & Surfaces
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE2E8F0);

  // Brand Primary (Royal Cobalt)
  static const Color primary = Color(0xFF2563EB);
  static const Color cobaltDeep = Color(0xFF1D4ED8);
  static const Color primarySoft = Color(0xFFEFF6FF);

  // Secondary / CTA Accent (Energetic Tangerine)
  static const Color accent = Color(0xFFF97316);
  static const Color accentSoft = Color(0xFFFFF7ED);

  // Trade Badge Tints
  static const Color plumberBg = Color(0xFFDBEAFE);
  static const Color plumberText = Color(0xFF1D4ED8);
  static const Color electricianBg = Color(0xFFFFEDD5);
  static const Color electricianText = Color(0xFFC2410C);

  // Status Tints
  static const Color acceptedBg = Color(0xFFDCFCE7);
  static const Color acceptedText = Color(0xFF15803D);
  static const Color acceptedBorder = Color(0xFF86EFAC);
  static const Color acceptedDarkText = Color(0xFF14532D);

  static const Color pendingBg = Color(0xFFFEF3C7);
  static const Color pendingText = Color(0xFFB45309);

  // Locked Card Colors
  static const Color lockedBg = Color(0xFFF1F5F9);
  static const Color lockedBorder = Color(0xFFCBD5E1);

  // Text Ink & Neutrals
  static const Color ink = Color(0xFF1E293B);
  static const Color muted = Color(0xFF64748B);
  static const Color starAmber = Color(0xFFF59E0B);
}

class AppTheme {
  static TextStyle heading({
    double size = 23,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.ink,
    double? letterSpacing,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: size.sp,
      fontWeight: weight,
      color: color,
      letterSpacing: letterSpacing ?? -0.4,
      height: height,
    );
  }

  static TextStyle body({
    double size = 12,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.ink,
    double? height,
    double? letterSpacing,
  }) {
    return GoogleFonts.inter(
      fontSize: size.sp,
      fontWeight: weight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData get lightTheme {
    final baseTextTheme = GoogleFonts.interTextTheme();
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.accent,
        surface: AppColors.surface,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.ink,
      ),
      textTheme: baseTextTheme.apply(
        bodyColor: AppColors.ink,
        displayColor: AppColors.ink,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        hintStyle: GoogleFonts.inter(
          fontSize: 12,
          color: AppColors.muted,
        ),
      ),
    );
  }
}
