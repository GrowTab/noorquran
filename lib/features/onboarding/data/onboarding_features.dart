import 'package:flutter/material.dart';

class OnboardingFeature {
  const OnboardingFeature({required this.icon, required this.title, required this.description});

  final IconData icon;
  final String title;
  final String description;
}

const List<OnboardingFeature> kOnboardingFeatures = [
  OnboardingFeature(
    icon: Icons.menu_book_rounded,
    title: 'Complete Quran',
    description: 'Read every Surah beautifully formatted for your eyes.',
  ),
  OnboardingFeature(
    icon: Icons.headphones_rounded,
    title: 'Audio Recitation',
    description: 'Listen from world-renowned reciters in HD.',
  ),
  OnboardingFeature(
    icon: Icons.search_rounded,
    title: 'Smart Search',
    description: 'Find specific Surahs and Ayahs instantly with AI.',
  ),
  OnboardingFeature(
    icon: Icons.star_rounded,
    title: 'Bookmarks',
    description: 'Continue exactly where you left off, synchronized.',
  ),
  OnboardingFeature(
    icon: Icons.cloud_off_rounded,
    title: 'Offline Reading',
    description: 'Download and read anywhere without internet.',
  ),
  OnboardingFeature(
    icon: Icons.widgets_rounded,
    title: 'Home Screen Widget',
    description: 'Add the widget to see prayer times and resume your last Ayah at a glance.',
  ),
];
