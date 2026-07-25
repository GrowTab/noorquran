import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/theme/app_colors.dart';

/// The wordmark header repeated across onboarding steps. Onboarding
/// precedes any drawer or settings destination, so there's nothing for a
/// menu/settings glyph to navigate to.
class OnboardingTopBar extends StatelessWidget {
  const OnboardingTopBar({super.key, this.color = AppColors.primary});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        'Noor Al-Quran',
        style: GoogleFonts.playfairDisplay(color: color, fontSize: 15, fontWeight: FontWeight.w700, letterSpacing: 0.5),
      ),
    );
  }
}
