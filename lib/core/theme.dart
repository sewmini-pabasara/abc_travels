import 'package:flutter/material.dart';

/// Use [AppTheme.light] and [AppTheme.dark].
class AppTheme {
  static const Color brandBlue = Color(0xFF046CB8);

  static ThemeData get light => _build(Brightness.light);
  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    // Soft blue-white page background in light mode, default surface in dark.
    final Color? page = isDark ? null : const Color(0xFFF4F8FD);

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Poppins',
      colorSchemeSeed: brandBlue,
      brightness: brightness,
      scaffoldBackgroundColor: page,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: page,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}