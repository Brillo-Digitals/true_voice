import 'package:flutter/material.dart';

class AppColors {
  static const Color bgBase = Color(0xFF0B0B14);
  static const Color bgSurface = Color(0xFF141420);
  static const Color bgElevated = Color(0xFF1C1C30);
  static const Color accentCoral = Color(0xFFFF5533);
  static const Color accentLime = Color(0xFFBEFF44);
  static const Color accentSoft = Color(0xFF6C63FF);
  static const Color textPrimary = Color(0xFFF2F2F7);
  static const Color textSecondary = Color(0xFF8A8AAA);
  static const Color textMuted = Color(0xFF505072);
  static const Color borderDefault = Color(0xFF1D1D2C);
}

class AppTheme {
  static ThemeData dark() {
    const textTheme = TextTheme(
      headlineLarge: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.15,
      ),
      headlineMedium: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.2,
      ),
      titleLarge: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 19,
        fontWeight: FontWeight.w600,
      ),
      titleMedium: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
      bodyLarge: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 14,
        height: 1.55,
      ),
      bodyMedium: TextStyle(
        color: AppColors.textSecondary,
        fontSize: 13,
        height: 1.55,
      ),
      bodySmall: TextStyle(
        color: AppColors.textMuted,
        fontSize: 11,
        letterSpacing: 0.2,
      ),
      labelLarge: TextStyle(
        color: AppColors.textPrimary,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
      labelMedium: TextStyle(
        color: AppColors.textMuted,
        fontSize: 10,
        letterSpacing: 0.9,
        fontWeight: FontWeight.w600,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.bgBase,
      canvasColor: AppColors.bgBase,
      colorScheme: const ColorScheme.dark(
        surface: AppColors.bgSurface,
        primary: AppColors.accentCoral,
        secondary: AppColors.accentSoft,
        onSurface: AppColors.textPrimary,
        onPrimary: Colors.white,
      ),
      textTheme: textTheme,
      dividerColor: AppColors.borderDefault,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgBase,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        centerTitle: true,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgElevated,
        hintStyle: textTheme.bodyMedium,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderDefault),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderDefault),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.accentCoral,
            width: 1.2,
          ),
        ),
      ),
    );
  }

  static List<BoxShadow> softShadow = const [
    BoxShadow(color: Color(0x20000000), blurRadius: 18, offset: Offset(0, 8)),
  ];
}
