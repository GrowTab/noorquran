import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/hadith_providers.dart';

class HadithListScreen extends ConsumerWidget {
  final String collectionId;
  final int bookNumber;

  const HadithListScreen({super.key, required this.collectionId, required this.bookNumber});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hadithsAsync = ref.watch(hadithsInBookProvider((collectionId: collectionId, bookNumber: bookNumber)));

    return Scaffold(
      appBar: AppBar(title: const Text('Hadiths')),
      body: hadithsAsync.when(
        loading: () => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: 6,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (_, _) => const AppSkeleton(height: 90),
        ),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load hadiths for this chapter.',
          onRetry: () => ref.invalidate(hadithsInBookProvider((collectionId: collectionId, bookNumber: bookNumber))),
        ),
        data: (hadiths) => ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: hadiths.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final hadith = hadiths[index];
            return PremiumCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              onTap: () => context.pushHadithDetail(collectionId, hadith.hadithNumber),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hadith.translationText,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    hadith.referenceNumber,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
