import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../common/widgets/premium_empty_state.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/collection.dart';
import '../providers/collection_providers.dart';

class CollectionDetailScreen extends ConsumerWidget {
  final String collectionId;

  const CollectionDetailScreen({super.key, required this.collectionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = ref.watch(collectionByIdProvider(collectionId));

    if (collection == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const PremiumEmptyState(
          icon: Icons.folder_off_outlined,
          title: 'Collection Not Found',
          description: 'This collection may have been deleted.',
        ),
      );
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
          ? const PremiumEmptyState(
              icon: Icons.bookmark_border,
              title: 'No Ayahs Yet',
              description: 'Ayahs you add to this collection will appear here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: collection.ayahs.length,
              itemBuilder: (context, index) {
                final ayah = collection.ayahs[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: _CollectionAyahCard(
                    ayah: ayah,
                    onTap: () => context.pushSurah(ayah.surahNumber),
                    onRemove: () => ref
                        .read(collectionsNotifierProvider.notifier)
                        .removeAyah(collection.id, ayah.globalAyahNumber),
                  ),
                ).animate().fadeIn(duration: 300.ms, delay: (index * 30).ms).slideY(
                      begin: 0.05,
                      end: 0,
                      duration: 300.ms,
                      delay: (index * 30).ms,
                    );
              },
            ),
    );
  }
}

class _CollectionAyahCard extends StatelessWidget {
  final CollectionAyah ayah;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _CollectionAyahCard({required this.ayah, required this.onTap, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumCard(
      onTap: onTap,
      borderRadius: AppRadius.lgRadius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${ayah.surahNameEnglish} : ${ayah.ayahNumberInSurah}',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.close, size: 18),
                onPressed: onRemove,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            ayah.arabicText,
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.arabicAyah(fontSize: 22),
          ),
          const SizedBox(height: AppSpacing.sm),
          Divider(color: theme.colorScheme.onSurface.withValues(alpha: 0.06)),
          const SizedBox(height: AppSpacing.xs),
          Text(ayah.translationText, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
