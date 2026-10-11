import 'package:flutter/material.dart';

class AppColors {
  // Primary brand palette - Cyber Electric Purple & Neon Cyan
  static const Color primary = Color(0xFF8B5CF6);
  static const Color primaryDark = Color(0xFF6D28D9);
  static const Color primaryLight = Color(0xFFA78BFA);
  static const Color primaryGradientStart = Color(0xFF7C3AED);
  static const Color primaryGradientEnd = Color(0xFF2563EB);

  // Secondary & Accents
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color accentTeal = Color(0xFF14B8A6);
  static const Color accentEmerald = Color(0xFF10B981);
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentRose = Color(0xFFF43F5E);
  static const Color accentViolet = Color(0xFF8B5CF6);

  // Dark Theme Backgrounds & Surfaces (Glassmorphic Midnight)
  static const Color darkBackground = Color(0xFF0B0F19);
  static const Color darkSurface = Color(0xFF131B2E);
  static const Color darkCard = Color(0xFF1E293B);
  static const Color darkGlass = Color(0x331E293B);
  static const Color darkGlassBorder = Color(0x3394A3B8);

  // Light Theme Backgrounds & Surfaces
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFF1F5F9);
  static const Color lightGlass = Color(0x66FFFFFF);
  static const Color lightGlassBorder = Color(0x22CBD5E1);

  // Text Colors
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textMutedDark = Color(0xFF64748B);

  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);
  static const Color textMutedLight = Color(0xFF94A3B8);

  // Category Colors
  static const Color categoryStudy = Color(0xFF38BDF8);
  static const Color categoryGym = Color(0xFFF43F5E);
  static const Color categoryWork = Color(0xFF818CF8);
  static const Color categorySleep = Color(0xFFA855F7);
  static const Color categoryMeal = Color(0xFFF59E0B);
  static const Color categoryMeeting = Color(0xFF10B981);
  static const Color categoryOther = Color(0xFF64748B);

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryGradientStart, primaryGradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentCyan, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient flameGradient = LinearGradient(
    colors: [Color(0xFFFF5722), Color(0xFFFF9800), Color(0xFFFFEB3B)],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
  );

  static const LinearGradient glassGradientDark = LinearGradient(
    colors: [Color(0x301E293B), Color(0x150F172A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
