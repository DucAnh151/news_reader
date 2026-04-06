import 'package:flutter/material.dart';

// ── Màu cố định (không đổi theo theme) ──────────────────────────────────────
class AppColors {
  // Brand – luôn giữ nguyên
  static const Color primary     = Color(0xFF00A862);
  static const Color primaryDark = Color(0xFF007A48);
  static const Color hotRed      = Color(0xFFE53935);
  static const Color live        = Color(0xFF4CAF50);

  // Dark palette
  static const Color darkBg          = Color(0xFF0F0F0F);
  static const Color darkSurface     = Color(0xFF1A1A1A);
  static const Color darkSurfaceHigh = Color(0xFF242424);
  static const Color darkTextHigh    = Color(0xFFEEEEEE);
  static const Color darkTextMed     = Color(0xFFAAAAAA);
  static const Color darkTextLow     = Color(0xFF555555);
  static const Color darkDivider     = Color(0xFF2A2A2A);
  static const Color darkBadge       = Color(0xFF0D2B1E);

  // Light palette
  static const Color lightBg          = Color(0xFFF5F5F5);
  static const Color lightSurface     = Color(0xFFFFFFFF);
  static const Color lightSurfaceHigh = Color(0xFFEEEEEE);
  static const Color lightTextHigh    = Color(0xFF111111);
  static const Color lightTextMed     = Color(0xFF444444);
  static const Color lightTextLow     = Color(0xFFAAAAAA);
  static const Color lightDivider     = Color(0xFFE0E0E0);
  static const Color lightBadge       = Color(0xFFE6F7F1);

  // Fallback tĩnh (giữ để không break import cũ)
  static const Color bg          = darkBg;
  static const Color surface     = darkSurface;
  static const Color surfaceHigh = darkSurfaceHigh;
  static const Color textHigh    = darkTextHigh;
  static const Color textMed     = darkTextMed;
  static const Color textLow     = darkTextLow;
  static const Color divider     = darkDivider;
  static const Color badge       = darkBadge;
}

// ── Extension tiện ích – dùng trong widget thay cho AppColors.xxx ────────────
extension AppColorsX on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  Color get cBg          => isDark ? AppColors.darkBg          : AppColors.lightBg;
  Color get cSurface     => isDark ? AppColors.darkSurface     : AppColors.lightSurface;
  Color get cSurfaceHigh => isDark ? AppColors.darkSurfaceHigh : AppColors.lightSurfaceHigh;
  Color get cTextHigh    => isDark ? AppColors.darkTextHigh    : AppColors.lightTextHigh;
  Color get cTextMed     => isDark ? AppColors.darkTextMed     : AppColors.lightTextMed;
  Color get cTextLow     => isDark ? AppColors.darkTextLow     : AppColors.lightTextLow;
  Color get cDivider     => isDark ? AppColors.darkDivider     : AppColors.lightDivider;
  Color get cBadge       => isDark ? AppColors.darkBadge       : AppColors.lightBadge;
}

// ── ThemeData ────────────────────────────────────────────────────────────────
class AppTheme {
  static ThemeData get dark => _build(Brightness.dark);
  static ThemeData get light => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg          = isDark ? AppColors.darkBg          : AppColors.lightBg;
    final surface     = isDark ? AppColors.darkSurface     : AppColors.lightSurface;
    final surfaceHigh = isDark ? AppColors.darkSurfaceHigh : AppColors.lightSurfaceHigh;
    final textHigh    = isDark ? AppColors.darkTextHigh    : AppColors.lightTextHigh;
    final textMed     = isDark ? AppColors.darkTextMed     : AppColors.lightTextMed;
    final textLow     = isDark ? AppColors.darkTextLow     : AppColors.lightTextLow;
    final divider     = isDark ? AppColors.darkDivider     : AppColors.lightDivider;

    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      primaryColor: AppColors.primary,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.primary,
        onSecondary: Colors.white,
        surface: surface,
        onSurface: textHigh,
        error: AppColors.hotRed,
        onError: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        elevation: 0,
        iconTheme: IconThemeData(color: textHigh),
        titleTextStyle: TextStyle(
          color: textHigh,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      cardColor: surface,
      dividerColor: divider,
      tabBarTheme: TabBarTheme(
        indicatorColor: AppColors.primary,
        labelColor: textHigh,
        unselectedLabelColor: textLow,
        labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        unselectedLabelStyle: const TextStyle(fontSize: 14),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: bg,
      ),
      textTheme: TextTheme(
        headlineLarge: TextStyle(
            color: textHigh, fontSize: 21,
            fontWeight: FontWeight.w800, height: 1.35),
        headlineMedium: TextStyle(
            color: textHigh, fontSize: 17,
            fontWeight: FontWeight.w700, height: 1.3),
        bodyLarge: TextStyle(
            color: textHigh, fontSize: 15, height: 1.6),
        bodyMedium: TextStyle(
            color: textMed, fontSize: 13, height: 1.5),
        labelSmall: TextStyle(color: textLow, fontSize: 11),
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: textLow),
        border: InputBorder.none,
      ),
    );
  }
}