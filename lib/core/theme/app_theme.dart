import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const deep = Color(0xFF0F4C81);
  static const night = Color(0xFF0B2F4F);
  static const turquoise = Color(0xFF19C3B1);
  static const onTurquoise = Color(0xFF062235);
}

class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(Brightness.light);

  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.deep,
      brightness: brightness,
    ).copyWith(
      secondary: AppColors.turquoise,
      onSecondary: AppColors.onTurquoise,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor:
            brightness == Brightness.light ? AppColors.deep : AppColors.night,
        foregroundColor: Colors.white,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.secondary,
        foregroundColor: scheme.onSecondary,
      ),
    );
  }
}