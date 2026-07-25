import 'package:flutter/material.dart';

/// Full-bleed backdrop shared by the splash screen and every onboarding
/// step — the image sits behind [child], ignoring safe-area insets so it
/// reaches the very top and bottom edges.
class OnboardingBackground extends StatelessWidget {
  const OnboardingBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image.asset('assets/images/background.png', fit: BoxFit.cover),
        ),
        child,
      ],
    );
  }
}
