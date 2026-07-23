import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Typography tokens. Latin text uses Google Fonts (Poppins), Arabic Quran
/// text uses the bundled Uthmanic Hafs font for authentic Mushaf rendering.
class AppTextStyles {
  const AppTextStyles._();

  static TextTheme textTheme(Color baseColor) => TextTheme(
        displayLarge: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w600, color: baseColor),
        headlineMedium: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, color: baseColor),
        titleLarge: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: baseColor),
        titleMedium: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: baseColor),
        bodyLarge: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w400, color: baseColor),
        bodyMedium: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w400, color: baseColor),
        labelLarge: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: baseColor),
      );

  static const String arabicFontFamily = 'UthmanicHafs';
  static const String arabicFallbackFontFamily = 'Amiri';

  static TextStyle arabicAyah({double fontSize = 26, Color? color, double height = 1.9}) => TextStyle(
        fontFamily: arabicFontFamily,
        fontFamilyFallback: const [arabicFallbackFontFamily],
        fontSize: fontSize,
        height: height,
        color: color,
      );
}
