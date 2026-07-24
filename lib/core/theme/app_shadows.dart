import 'package:flutter/material.dart';

class AppShadows {
  const AppShadows._();

  static List<BoxShadow> subtle({bool dark = false}) => [
        BoxShadow(
          color: (dark ? Colors.black : const Color(0xFF0B6B57)).withValues(alpha: dark ? 0.24 : 0.06),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> card({bool dark = false}) => [
        BoxShadow(
          color: (dark ? Colors.black : const Color(0xFF0B6B57)).withValues(alpha: dark ? 0.32 : 0.09),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> floating({bool dark = false}) => [
        BoxShadow(
          color: (dark ? Colors.black : const Color(0xFF0B6B57)).withValues(alpha: dark ? 0.4 : 0.14),
          blurRadius: 28,
          offset: const Offset(0, 12),
        ),
      ];
}
