import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color background = Color(0xFF0A0E14);
  static const Color surface = Color(0xFF161B22);
  static const Color primary = Color(0xFF00FF41); // Cyberpunk Green
  static const Color primaryDim = Color(0xFF008F11);
  static const Color error = Color(0xFFFF0055); // Neon Red
  static const Color accent = Color(0xFF00E5FF); // Cyan
  static const Color textMain = Color(0xFFE6EDF3);
  static const Color textDim = Color(0xFF8B949E);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: background,
      primaryColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: surface,
        error: error,
        background: background,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.pressStart2p(
          color: textMain,
          fontSize: 24,
        ),
        displayMedium: GoogleFonts.pressStart2p(
          color: textMain,
          fontSize: 18,
        ),
        bodyLarge: GoogleFonts.robotoMono(
          color: textMain,
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.robotoMono(
          color: textDim,
          fontSize: 14,
        ),
        labelLarge: GoogleFonts.robotoMono(
          color: background,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: background,
          textStyle: GoogleFonts.robotoMono(fontWeight: FontWeight.bold),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2), // Brutalist/Sharp
          ),
        ),
      ),
    );
  }
}
