import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/hadith_providers.dart';

class HadithChaptersScreen extends ConsumerWidget {
  final String collectionId;
  final int bookNumber;

  const HadithChaptersScreen({super.key, required this.collectionId, required this.bookNumber});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chaptersAsync = ref.watch(hadithChaptersProvider((collectionId: collectionId, bookNumber: bookNumber)));

    return Scaffold(
      appBar: AppBar(title: const Text('Chapters')),
      body: chaptersAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: 6,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, _) => const AppSkeleton(height: 64),
        ),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load chapters for this book.',
          onRetry: () => ref.invalidate(hadithChaptersProvider((collectionId: collectionId, bookNumber: bookNumber))),
        ),
        data: (chapters) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: chapters.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final chapter = chapters[index];
            return PremiumCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              onTap: () => context.pushHadithList(collectionId, bookNumber),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(chapter.name, style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          '${chapter.hadithCount} hadiths',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
