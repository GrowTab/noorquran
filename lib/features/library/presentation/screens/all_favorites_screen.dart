import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../widgets/favorites_section.dart';

/// Full, unbounded view of every favorited ayah and hadith — reached via
/// "See all" from the Library preview, which only ever shows the most
/// recent few. The data itself already persists in Hive until the user
/// explicitly un-favorites something; this screen just doesn't cap it.
class AllFavoritesScreen extends StatelessWidget {
  const AllFavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('All Favorites')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: const FavoritesSection(),
        ),
      ),
    );
  }
}
