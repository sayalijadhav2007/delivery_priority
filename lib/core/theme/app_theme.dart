import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData? light;

  // 🌞 Light Theme
  static ThemeData get lightTheme {
    const background = Color(0xFF0B0B0F);
    const surface = Color(0xFF1A1A1F);
    const neonGreen = Color(0xFF22E87C);
    const neonPink = Color(0xFFFF4DA6);
    const neonYellow = Color(0xFFF5E960);
    const neonBlue = Color(0xFF2D9CFF);
    const neonPurple = Color(0xFF7B5CFF);
    final baseScheme = ColorScheme.fromSeed(
      seedColor: neonPurple,
      brightness: Brightness.dark,
    );
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      cardColor: surface,
      colorScheme: baseScheme.copyWith(
        primary: neonGreen,
        onPrimary: Colors.black,
        secondary: neonPink,
        onSecondary: Colors.white,
        tertiary: neonYellow,
        onTertiary: Colors.black,
        error: const Color(0xFFE056B5),
        onError: Colors.white,
        surface: surface,
        onSurface: Colors.white,
        outline: const Color(0xFF2B2B35),
      ),
      fontFamily: 'Inter',
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
        headlineMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w700),
        headlineSmall: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        titleLarge: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        titleMedium: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          shape: const StadiumBorder(),
          backgroundColor: neonPurple,
          foregroundColor: Colors.white,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(double.infinity, 52),
          shape: const StadiumBorder(),
          foregroundColor: Colors.white,
          side: const BorderSide(color: neonBlue),
        ),
      ),
      cardTheme: const CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(24)),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Color(0xFF111118),
        selectedItemColor: neonGreen,
        unselectedItemColor: Color(0xFF8A8A96),
        type: BottomNavigationBarType.fixed,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFF16161C),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF2B2B35)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF2B2B35)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: neonGreen),
        ),
      ),
    );
  }

  // 🌙 Dark Theme
  static ThemeData get darkTheme {
    return lightTheme;
  }
}
