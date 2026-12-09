import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'cyber_colors.dart';

class CyberTheme {
  const CyberTheme._();

  static ThemeData build() {
    final baseText = GoogleFonts.spaceGroteskTextTheme(
      ThemeData.dark().textTheme,
    );

    final colorScheme = const ColorScheme.dark(
      primary: CyberColors.cyberRed,
      onPrimary: CyberColors.primaryText,
      secondary: CyberColors.electricCyan,
      onSecondary: CyberColors.midnightBlack,
      tertiary: CyberColors.neonOrange,
      surface: CyberColors.secondaryBlack,
      onSurface: CyberColors.primaryText,
      error: Color(0xFFFF5252),
      onError: CyberColors.primaryText,
      outline: CyberColors.borderGlow,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CyberColors.midnightBlack,
      textTheme: baseText.copyWith(
        displayLarge: GoogleFonts.orbitron(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          color: CyberColors.primaryText,
        ),
        headlineMedium: GoogleFonts.orbitron(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: CyberColors.primaryText,
        ),
        titleLarge: baseText.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: CyberColors.primaryText,
        ),
        bodyLarge: baseText.bodyLarge?.copyWith(color: CyberColors.primaryText),
        bodyMedium: baseText.bodyMedium?.copyWith(
          color: CyberColors.secondaryText,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: CyberColors.primaryText,
      ),
      cardTheme: CardThemeData(
        color: CyberColors.secondaryBlack,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: CyberColors.electricCyan.withValues(alpha: 0.22),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CyberColors.elevatedSurface,
        hintStyle: const TextStyle(color: CyberColors.secondaryText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: CyberColors.borderGlow),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: CyberColors.borderGlow),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: CyberColors.electricCyan,
            width: 1.5,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CyberColors.cyberRed,
          foregroundColor: CyberColors.primaryText,
          minimumSize: const Size(48, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: GoogleFonts.orbitron(
            fontWeight: FontWeight.w700,
            letterSpacing: 1.1,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}
