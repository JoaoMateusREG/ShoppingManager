import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const primary = Color(0xFF1A1F3C);
  static const accent = Color(0xFF6C63FF);
  static const accentAlt = Color(0xFF00D4AA);
  static const surface = Color(0xFF252A4A);
  static const surfaceLight = Color(0xFF2F3560);
  static const cardBg = Color(0xFF1E2340);
  static const error = Color(0xFFFF4757);
  static const success = Color(0xFF2ED573);
  static const warning = Color(0xFFFFD32A);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFFB0B7D3);
  static const divider = Color(0xFF3A4070);

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accentAlt,
        surface: surface,
        error: error,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.poppins(
          color: textPrimary, fontWeight: FontWeight.w700, fontSize: 32),
        displayMedium: GoogleFonts.poppins(
          color: textPrimary, fontWeight: FontWeight.w600, fontSize: 24),
        headlineMedium: GoogleFonts.poppins(
          color: textPrimary, fontWeight: FontWeight.w600, fontSize: 20),
        titleLarge: GoogleFonts.poppins(
          color: textPrimary, fontWeight: FontWeight.w600, fontSize: 18),
        titleMedium: GoogleFonts.poppins(
          color: textPrimary, fontWeight: FontWeight.w500, fontSize: 16),
        bodyLarge: GoogleFonts.poppins(
          color: textPrimary, fontSize: 16),
        bodyMedium: GoogleFonts.poppins(
          color: textSecondary, fontSize: 14),
        labelLarge: GoogleFonts.poppins(
          color: textPrimary, fontWeight: FontWeight.w600, fontSize: 14),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: primary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          color: textPrimary, fontWeight: FontWeight.w600, fontSize: 18),
        iconTheme: const IconThemeData(color: textPrimary),
      ),
      cardTheme: CardThemeData(
        color: cardBg,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: divider, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accent, width: 2),
        ),
        labelStyle: const TextStyle(color: textSecondary),
        hintStyle: const TextStyle(color: textSecondary),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accent,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accent,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: cardBg,
        selectedItemColor: accent,
        unselectedItemColor: textSecondary,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: divider, thickness: 1),
    );
  }

  // Card gradient colors
  static const cardColors = [
    [Color(0xFF6C63FF), Color(0xFF3A3080)],
    [Color(0xFF00D4AA), Color(0xFF007A62)],
    [Color(0xFFFF6B6B), Color(0xFF8B0000)],
    [Color(0xFFFFB347), Color(0xFF8B5E00)],
    [Color(0xFF48CFAD), Color(0xFF1A6B55)],
    [Color(0xFFAC92EC), Color(0xFF5B3DA8)],
    [Color(0xFF4FC3F7), Color(0xFF0277BD)],
    [Color(0xFFFF8A65), Color(0xFFBF360C)],
  ];

  static Color hexToColor(String hex) {
    final h = hex.replaceAll('#', '');
    return Color(int.parse('FF$h', radix: 16));
  }
}
