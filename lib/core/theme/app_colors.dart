import 'package:flutter/material.dart';

/// Central color palette. Deep teal + emerald + gold accents evoke a
/// premium, modern Islamic aesthetic without leaning on literal
/// ornamentation. Icon-facing colors (`primary`/`secondary`) are kept dark
/// and saturated enough to meet contrast against light surfaces — previous
/// lighter greens read as washed-out against `backgroundLight`.
class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFF0F4C5C);
  static const Color primaryDark = Color(0xFF0A3743);
  static const Color primaryLight = Color(0xFF3D7E93);
  static const Color secondary = Color(0xFF0B6E4F);
  static const Color secondaryDark = Color(0xFF074E38);
  static const Color accentGold = Color(0xFFC89B3C);

  static const Color backgroundLight = Color(0xFFF8F7F2);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color backgroundDark = Color(0xFF0D1512);
  static const Color surfaceDark = Color(0xFF152420);

  static const Color textPrimaryLight = Color(0xFF1B1D1B);
  static const Color textSecondaryLight = Color(0xFF5C6660);
  static const Color textPrimaryDark = Color(0xFFEFF3F1);
  static const Color textSecondaryDark = Color(0xFFA3B0AB);

  static const Color error = Color(0xFFBA1A1A);
}
