import 'package:flutter/material.dart';

import '../../../../common/widgets/premium_empty_state.dart';

/// Reusable placeholder for Library sections that aren't built yet
/// (Duas, Adhkar, Islamic Books, Prophets & Seerah). No fabricated
/// content — just an honest "coming soon" shell so the nav/route
/// structure is ready for a real content source later.
class LibraryComingSoonScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const LibraryComingSoonScreen({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: PremiumEmptyState(
        icon: icon,
        title: 'Coming soon',
        description: '$title content is on the roadmap and will appear here once a verified source is added.',
      ),
    );
  }
}
