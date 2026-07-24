import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/hadith_providers.dart';

/// Grid of the 10 curated Hadith collections. Fully local/static — no
/// loading state needed to list them (only drilling into one hits the
/// network/cache).
class HadithCollectionsScreen extends ConsumerWidget {
  const HadithCollectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(hadithCollectionsProvider);
    final downloaded = ref.watch(hadithDownloadedCollectionsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hadith'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.pushHadithSearch(collections.first.id),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: AppSpacing.md,
          crossAxisSpacing: AppSpacing.md,
          childAspectRatio: 0.95,
        ),
        itemCount: collections.length,
        itemBuilder: (context, index) {
          final collection = collections[index];
          final isDownloaded = downloaded.contains(collection.id);
          return PremiumCard(
            padding: const EdgeInsets.all(AppSpacing.md),
            onTap: () => context.pushHadithBooks(collection.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Icon(Icons.menu_book_rounded, color: AppColors.accentGold),
                    if (isDownloaded)
                      const Icon(Icons.offline_pin_rounded, size: 18, color: AppColors.accentGold),
                  ],
                ),
                const Spacer(),
                Text(
                  collection.arabicName,
                  style: AppTextStyles.arabicAyah(fontSize: 20),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(collection.name, style: Theme.of(context).textTheme.titleSmall, maxLines: 2),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${collection.totalHadiths} hadiths',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
