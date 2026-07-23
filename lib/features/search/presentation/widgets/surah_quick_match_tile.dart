import 'package:flutter/material.dart';

import '../../domain/entities/surah_quick_match.dart';

/// A Surah suggested directly by name/number match, shown above full-text
/// Ayah results.
class SurahQuickMatchTile extends StatelessWidget {
  final SurahQuickMatch match;
  final VoidCallback onTap;

  const SurahQuickMatchTile({super.key, required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: theme.colorScheme.primaryContainer,
        child: Text('${match.number}', style: theme.textTheme.bodyMedium),
      ),
      title: Text(match.nameEnglish),
      trailing: const Icon(Icons.chevron_right),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    );
  }
}
