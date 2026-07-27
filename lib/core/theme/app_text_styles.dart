import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  const AppTextStyles._();

  static TextTheme textTheme(Color baseColor) {
    final secondary = baseColor.withValues(alpha: 0.64);
    return TextTheme(
      displayLarge: GoogleFonts.poppins(fontSize: 34, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.5, color: baseColor),
      displayMedium: GoogleFonts.poppins(fontSize: 30, fontWeight: FontWeight.w700, height: 1.2, letterSpacing: -0.3, color: baseColor),
      displaySmall: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w600, height: 1.25, color: baseColor),
      headlineLarge: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.w600, height: 1.25, color: baseColor),
      headlineMedium: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, height: 1.3, color: baseColor),
      headlineSmall: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, height: 1.3, color: baseColor),
      titleLarge: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, height: 1.3, color: baseColor),
      titleMedium: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, height: 1.4, color: baseColor),
      titleSmall: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, height: 1.4, color: baseColor),
      bodyLarge: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5, color: baseColor),
      bodyMedium: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w400, height: 1.5, color: baseColor),
      bodySmall: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w400, height: 1.45, color: secondary),
      labelLarge: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, height: 1.3, color: baseColor),
      labelMedium: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: 0.2, color: secondary),
      labelSmall: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, height: 1.3, letterSpacing: 0.3, color: secondary),
    );
  }

  /// Text style for rendering Quranic (Uthmani script) Arabic text.
  ///
  /// Full ayah text from the Quran API includes Uthmani-specific annotation
  /// marks (small high marks, sukun/madda variants, etc.) beyond plain
  /// Modern Standard Arabic. Plain `GoogleFonts.amiri()` doesn't carry glyphs
  /// for several of those marks, which renders as overlapping/disconnected
  /// glyphs for full ayah text (short strings like a surah name usually
  /// don't hit those codepoints, so they looked fine while ayahs didn't).
  /// `amiriQuran` is the Mushaf-typesetting variant of Amiri built
  /// specifically to place Uthmani harakat/annotation marks correctly.
  static TextStyle arabicAyah({double fontSize = 26, Color? color, double height = 2.0}) {
    final base = GoogleFonts.amiriQuran(
      fontSize: fontSize,
      height: height,
      fontWeight: FontWeight.w400,
      color: color,
    );
    final fallback = GoogleFonts.scheherazadeNew().fontFamily;
    return fallback == null ? base : base.copyWith(fontFamilyFallback: [fallback]);
  }
}
