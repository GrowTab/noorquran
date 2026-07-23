import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/collection_providers.dart';

/// Shows every Ayah saved inside one Collection.
class CollectionDetailScreen extends ConsumerWidget {
  final String collectionId;

  const CollectionDetailScreen({super.key, required this.collectionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = ref.watch(collectionByIdProvider(collectionId));

    if (collection == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Collection not found.')));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(collection.name),
        actions: [
          if (!collection.isPreset)
            IconButton(
              tooltip: 'Delete Collection',
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                await ref.read(collectionsNotifierProvider.notifier).delete(collection.id);
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
        ],
      ),
      body: collection.ayahs.isEmpty
          ? const Center(child: Text('No Ayahs in this collection yet.'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final ayah in collection.ayahs)
                  Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => context.pushSurah(ayah.surahNumber),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${ayah.surahNameEnglish} : ${ayah.ayahNumberInSurah}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(color: Theme.of(context).colorScheme.outline),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.close, size: 18),
                                  onPressed: () => ref
                                      .read(collectionsNotifierProvider.notifier)
                                      .removeAyah(collection.id, ayah.globalAyahNumber),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              ayah.arabicText,
                              textAlign: TextAlign.right,
                              textDirection: TextDirection.rtl,
                              style: AppTextStyles.arabicAyah(fontSize: 22),
                            ),
                            const SizedBox(height: 8),
                            Text(ayah.translationText, style: Theme.of(context).textTheme.bodyMedium),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}
