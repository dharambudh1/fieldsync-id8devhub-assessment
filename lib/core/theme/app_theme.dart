import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Builds crisp Light and Dark [ThemeData] using [AppColors] tokens.
class AppTheme {
  AppTheme._();

  /// Returns the default high-contrast light theme.
  static ThemeData light() => _build(
    brightness: Brightness.light,
    background: AppColors.lightBg,
    surface: AppColors.lightSurface,
    border: AppColors.lightBorder,
    primary: AppColors.brandPrimary,
    onPrimary: Colors.white,
    accent: AppColors.brandAccent,
    error: AppColors.danger,
    textPrimary: AppColors.lightTextPrimary,
    textSecondary: AppColors.lightTextSecondary,
    textMuted: AppColors.lightTextMuted,
    snackBg: AppColors.brandPrimary,
    snackText: Colors.white,
  );

  /// Returns the sleek dark theme for low-light field conditions.
  static ThemeData dark() => _build(
    brightness: Brightness.dark,
    background: AppColors.darkBg,
    surface: AppColors.darkSurface,
    border: AppColors.darkBorder,
    primary: AppColors.darkTextPrimary,
    onPrimary: AppColors.darkBg,
    accent: AppColors.brandAccentDark,
    error: AppColors.dangerDark,
    textPrimary: AppColors.darkTextPrimary,
    textSecondary: AppColors.darkTextSecondary,
    textMuted: AppColors.darkTextMuted,
    snackBg: AppColors.darkSurfaceSubtle,
    snackText: AppColors.darkTextPrimary,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color border,
    required Color primary,
    required Color onPrimary,
    required Color accent,
    required Color error,
    required Color textPrimary,
    required Color textSecondary,
    required Color textMuted,
    required Color snackBg,
    required Color snackText,
  }) {
    final scheme = ColorScheme.fromSeed(
      seedColor: accent,
      brightness: brightness,
      surface: surface,
      primary: primary,
      onPrimary: onPrimary,
      secondary: accent,
      onSecondary: onPrimary,
      error: error,
      outline: border,
    );

    final rounded10 = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: border),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        iconTheme: IconThemeData(color: textPrimary, size: 20),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: border),
        ),
      ),
      dividerTheme: DividerThemeData(color: border, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.all(14),
        border: outline,
        enabledBorder: outline,
        focusedBorder: outline.copyWith(
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        errorBorder: outline.copyWith(borderSide: BorderSide(color: error)),
        hintStyle: TextStyle(color: textMuted, fontSize: 14),
        labelStyle: TextStyle(color: textSecondary, fontSize: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: rounded10,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          side: BorderSide(color: border),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: rounded10,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: snackBg,
        contentTextStyle: TextStyle(color: snackText, fontSize: 13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: brightness == Brightness.dark
              ? BorderSide(color: border)
              : BorderSide.none,
        ),
      ),
    );
  }
}
