import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../domain/entities/index_entry.dart';
import '../providers/quran_index_providers.dart';

const Map<QuranIndexCategory, IconData> _kCategoryIcons = {
  QuranIndexCategory.prophets: Icons.auto_awesome_outlined,
  QuranIndexCategory.people: Icons.people_outline,
  QuranIndexCategory.places: Icons.place_outlined,
  QuranIndexCategory.nations: Icons.groups_outlined,
  QuranIndexCategory.animals: Icons.pets_outlined,
  QuranIndexCategory.mountains: Icons.terrain_outlined,
  QuranIndexCategory.objects: Icons.category_outlined,
  QuranIndexCategory.events: Icons.event_outlined,
};

/// Quran Index hub: browse Prophets, People, Places, Nations, Animals,
/// Mountains, Objects, and Events named or described in the Quran.
class QuranIndexCategoriesScreen extends ConsumerWidget {
  const QuranIndexCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(indexEntriesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Quran Index')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: QuranIndexCategory.values.length,
        itemBuilder: (context, index) {
          final category = QuranIndexCategory.values[index];
          final count = entries.where((e) => e.category == category).length;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(_kCategoryIcons[category], color: theme.colorScheme.onPrimaryContainer),
              ),
              title: Text(category.label, style: const TextStyle(fontWeight: FontWeight.w700)),
              trailing: Text('$count', style: theme.textTheme.bodyMedium),
              onTap: () => context.pushQuranIndexCategory(category.name),
            ),
          );
        },
      ),
    );
  }
}
