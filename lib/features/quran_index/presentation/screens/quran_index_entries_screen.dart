import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../domain/entities/index_entry.dart';
import '../providers/quran_index_providers.dart';

/// Every entry in one Quran Index category, each expandable to show its
/// verse references.
class QuranIndexEntriesScreen extends ConsumerWidget {
  final QuranIndexCategory category;

  const QuranIndexEntriesScreen({super.key, required this.category});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(entriesByCategoryProvider(category));

    return Scaffold(
      appBar: AppBar(title: Text(category.label)),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: entries.length,
        itemBuilder: (context, index) {
          final entry = entries[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ExpansionTile(
              title: Text(entry.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(entry.description),
              children: [
                for (final ref_ in entry.verses)
                  ListTile(
                    leading: const Icon(Icons.menu_book_outlined),
                    title: Text('${ref_.surahNameEnglish} : ${ref_.ayahNumberInSurah}'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.pushSurah(ref_.surahNumber),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
