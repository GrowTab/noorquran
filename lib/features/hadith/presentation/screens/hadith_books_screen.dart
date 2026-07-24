import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/hadith_collection.dart';
import '../providers/hadith_providers.dart';

class HadithBooksScreen extends ConsumerWidget {
  final String collectionId;

  const HadithBooksScreen({super.key, required this.collectionId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collection = findHadithCollection(collectionId);
    final booksAsync = ref.watch(hadithBooksProvider(collectionId));

    return Scaffold(
      appBar: AppBar(
        title: Text(collection?.name ?? 'Books'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => context.pushHadithSearch(collectionId),
          ),
        ],
      ),
      body: booksAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: 8,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, _) => const AppSkeleton(height: 64),
        ),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load books for this collection.',
          onRetry: () => ref.invalidate(hadithBooksProvider(collectionId)),
        ),
        data: (books) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: books.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final book = books[index];
            return PremiumCard(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              onTap: () => context.pushHadithChapters(collectionId, book.bookNumber),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${book.bookNumber}. ${book.name}', style: Theme.of(context).textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          '${book.hadithCount} hadiths',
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
