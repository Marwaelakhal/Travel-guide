import "package:flutter/material.dart";

class AppColors {
  static const teal = Color(0xFF0F6E6A);
  static const tealDark = Color(0xFF0B4F4C);
  static const sand = Color(0xFFFBF7F0);
  static const card = Colors.white;
  static const gold = Color(0xFFE2A93B);
  static const red = Color(0xFFE5484D);
  static const redSoft = Color(0xFFFDE8E8);
  static const text = Color(0xFF1F2328);
  static const muted = Color(0xFF6B7280);
  static const border = Color(0xFFECE6DA);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.teal,
      primary: AppColors.teal,
      surface: AppColors.sand,
    ),
    scaffoldBackgroundColor: AppColors.sand,
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.sand,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppColors.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      selectedColor: AppColors.text,
      side: const BorderSide(color: AppColors.border),
      shape: const StadiumBorder(),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.teal.withValues(alpha: 0.12),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
