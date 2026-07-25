import 'package:flutter/material.dart';

class DownloadBanner {
  const DownloadBanner({required this.icon, required this.title, required this.description});

  final IconData icon;
  final String title;
  final String description;
}

const List<DownloadBanner> kDownloadBanners = [
  DownloadBanner(
    icon: Icons.menu_book_rounded,
    title: 'Preparing your Quran...',
    description: 'Downloading all Surahs for offline reading.',
  ),
  DownloadBanner(
    icon: Icons.nights_stay_rounded,
    title: 'Offline Access',
    description: 'Read the Holy Quran anytime without internet.',
  ),
  DownloadBanner(
    icon: Icons.travel_explore_rounded,
    title: 'Fast Search',
    description: 'Instantly search Surahs, Juz, Ayahs and bookmarks.',
  ),
  DownloadBanner(
    icon: Icons.star_rounded,
    title: 'Bookmarks',
    description: 'Continue exactly where you left off.',
  ),
  DownloadBanner(
    icon: Icons.graphic_eq_rounded,
    title: 'Audio Ready',
    description: 'Preparing Quran resources for a better experience.',
  ),
  DownloadBanner(
    icon: Icons.favorite_rounded,
    title: 'Almost Ready',
    description: 'Your Quran is being prepared securely.',
  ),
];
