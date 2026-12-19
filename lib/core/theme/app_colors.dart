import 'package:flutter/material.dart';

/// Color tokens for the ionio.ai-inspired minimalist palette.
///
/// Using semantic tokens keeps widgets concise and ensures Light and Dark
/// themes maintain sharp contrast across indoor and bright outdoor field use.
class AppColors {
  AppColors._();

  // Brand & status accents
  static const Color brandPrimary = Color(0xFF18181B);
  static const Color brandAccent = Color(0xFF2563EB);
  static const Color brandAccentDark = Color(0xFF60A5FA);

  static const Color success = Color(0xFF059669);
  static const Color successDark = Color(0xFF34D399);
  static const Color warning = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerDark = Color(0xFFF87171);
  static const Color info = Color(0xFF2563EB);
  static const Color infoDark = Color(0xFF60A5FA);
  static const Color outcomeDemo = Color(0xFF7C3AED);
  static const Color outcomeDemoDark = Color(0xFFA78BFA);
  static const Color outcomeNoOrder = Color(0xFF52525B);
  static const Color outcomeNoOrderDark = Color(0xFFA1A1AA);

  // Light surfaces & text
  static const Color lightBg = Color(0xFFFAFAFA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceSubtle = Color(0xFFF4F4F5);
  static const Color lightBorder = Color(0xFFE4E4E7);
  static const Color lightTextPrimary = Color(0xFF09090B);
  static const Color lightTextSecondary = Color(0xFF52525B);
  static const Color lightTextMuted = Color(0xFF71717A);

  // Dark surfaces & text
  static const Color darkBg = Color(0xFF09090B);
  static const Color darkSurface = Color(0xFF111113);
  static const Color darkSurfaceSubtle = Color(0xFF18181B);
  static const Color darkBorder = Color(0xFF27272A);
  static const Color darkTextPrimary = Color(0xFFFAFAFA);
  static const Color darkTextSecondary = Color(0xFFA1A1AA);
  static const Color darkTextMuted = Color(0xFF71717A);
}
