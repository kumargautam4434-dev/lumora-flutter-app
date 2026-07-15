import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Core palette
  static const Color background = Color(0xFF080118);
  static const Color surface = Color(0xFF130928);
  static const Color violet = Color(0xFF7C3AED);
  static const Color deepViolet = Color(0xFF6B21A8);
  static const Color indigo = Color(0xFF4338CA);
  static const Color accent = Color(0xFF60A5FA);
  static const Color glow = Color(0xFF818CF8);
  static const Color softPink = Color(0xFFEC4899);
  static const Color mint = Color(0xFF34D399);

  static const List<Color> bgGradient = [
    Color(0xFF080118),
    Color(0xFF0F0627),
    Color(0xFF060D1F),
  ];

  static LinearGradient get glassGradient => LinearGradient(
        colors: [
          Colors.white.withOpacity(0.10),
          Colors.white.withOpacity(0.04),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get violetGradient => const LinearGradient(
        colors: [Color(0xFF7C3AED), Color(0xFF4338CA)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get blueGlowGradient => const LinearGradient(
        colors: [Color(0xFF3B82F6), Color(0xFF818CF8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get pinkGradient => const LinearGradient(
        colors: [Color(0xFFEC4899), Color(0xFF7C3AED)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get mintGradient => const LinearGradient(
        colors: [Color(0xFF34D399), Color(0xFF3B82F6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static BoxDecoration get glassBorder => BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.18),
          width: 1.5,
        ),
      );

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.dark(
        primary: violet,
        secondary: indigo,
        tertiary: accent,
        surface: surface,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(
        ThemeData.dark().textTheme,
      ).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.poppins(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
