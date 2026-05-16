import 'package:flutter/material.dart';

import '../models/mood.dart';

class AppTheme {
  AppTheme._();

  // Mood colors
  static const moodVeryHappy = Color(0xFFFFB347);
  static const moodHappy = Color(0xFF77DD77);
  static const moodNeutral = Color(0xFFBDBDBD);
  static const moodSad = Color(0xFF89CFF0);
  static const moodVerySad = Color(0xFFB39DDB);

  static Color moodColor(Mood mood) => switch (mood) {
        Mood.veryHappy => moodVeryHappy,
        Mood.happy => moodHappy,
        Mood.neutral => moodNeutral,
        Mood.sad => moodSad,
        Mood.verySad => moodVerySad,
      };

  // Warm palette
  static const primary = Color(0xFFFF8A65);
  static const primaryLight = Color(0xFFFFBB93);
  static const accent = Color(0xFFFFD54F);
  static const bgWarm = Color(0xFFFFF8F0);

  // Light theme
  static const lightBg = Color(0xFFFFF8F0);
  static const lightCard = Colors.white;
  static const lightText = Color(0xFF3E2723);
  static const lightTextSecondary = Color(0xFF8D6E63);
  static const lightDivider = Color(0xFFF0E0D0);

  // Dark theme
  static const darkBg = Color(0xFF1A1514);
  static const darkCard = Color(0xFF2C2422);
  static const darkSurface = Color(0xFF3D3430);
  static const darkText = Color(0xFFF5E6DC);
  static const darkTextSecondary = Color(0xFFB09A8E);

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: primary,
        brightness: Brightness.light,
        scaffoldBackgroundColor: lightBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: lightBg,
          foregroundColor: lightText,
          elevation: 0,
          centerTitle: true,
          scrolledUnderElevation: 0.5,
        ),
        cardTheme: CardThemeData(
          color: lightCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: lightCard,
          indicatorColor: const Color(0x33FF8A65),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: primary);
            }
            return const TextStyle(fontSize: 12, color: lightTextSecondary);
          }),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: lightCard,
          selectedItemColor: primary,
          unselectedItemColor: lightTextSecondary,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: lightBg,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: lightBg,
          selectedColor: const Color(0x33FF8A65),
          labelStyle: const TextStyle(color: lightText),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        dividerTheme: const DividerThemeData(color: lightDivider),
      );

  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        colorSchemeSeed: primary,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: darkBg,
        appBarTheme: const AppBarTheme(
          backgroundColor: darkBg,
          foregroundColor: darkText,
          elevation: 0,
          centerTitle: true,
          scrolledUnderElevation: 0.5,
        ),
        cardTheme: CardThemeData(
          color: darkCard,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: darkCard,
          indicatorColor: const Color(0x33FF8A65),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: primary);
            }
            return const TextStyle(fontSize: 12, color: darkTextSecondary);
          }),
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: darkCard,
          selectedItemColor: primary,
          unselectedItemColor: darkTextSecondary,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: darkSurface,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: primary),
          ),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: darkSurface,
          selectedColor: const Color(0x33FF8A65),
          labelStyle: const TextStyle(color: darkText),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        dividerTheme: const DividerThemeData(color: darkSurface),
      );
}
