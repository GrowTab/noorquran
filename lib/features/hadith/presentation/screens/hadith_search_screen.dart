import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../common/widgets/premium_empty_state.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/hadith_collection.dart';
import '../providers/hadith_providers.dart';
import '../widgets/highlighted_text.dart';

/// Local, full-text search across a single downloaded/cached collection —
/// no network round trip per keystroke.
class HadithSearchScreen extends ConsumerStatefulWidget {
  final String initialCollectionId;

  const HadithSearchScreen({super.key, required this.initialCollectionId});

  @override
  ConsumerState<HadithSearchScreen> createState() => _HadithSearchScreenState();
}

class _HadithSearchScreenState extends ConsumerState<HadithSearchScreen> {
  late String _collectionId;
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _collectionId = widget.initialCollectionId;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(hadithSearchQueryProvider);
    final collection = findHadithCollection(_collectionId);

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Search hadiths…',
            border: InputBorder.none,
          ),
          onChanged: (value) => ref.read(hadithSearchQueryProvider.notifier).state = value,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Align(
              alignment: Alignment.centerLeft,
              child: DropdownButton<String>(
                value: _collectionId,
                items: kAvailableHadithCollections
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name)))
                    .toList(),
                onChanged: (value) {
                  if (value == null) return;
                  setState(() => _collectionId = value);
                },
              ),
            ),
          ),
          Expanded(
            child: query.trim().isEmpty
                ? PremiumEmptyState(
                    icon: Icons.search_rounded,
                    title: 'Search ${collection?.name ?? 'Hadith'}',
                    description: 'Search the Arabic text, translation, reference, book, or chapter name.',
                  )
                : _SearchResults(collectionId: _collectionId, query: query),
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  final String collectionId;
  final String query;

  const _SearchResults({required this.collectionId, required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(hadithSearchResultsProvider((collectionId: collectionId, query: query)));

    return resultsAsync.when(
      loading: () => ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: 5,
        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
        itemBuilder: (_, _) => const AppSkeleton(height: 90),
      ),
      error: (error, _) => ErrorRetryView(
        message: 'Search is unavailable right now.',
        onRetry: () => ref.invalidate(hadithSearchResultsProvider((collectionId: collectionId, query: query))),
      ),
      data: (results) {
        if (results.isEmpty) {
          return const PremiumEmptyState(
            icon: Icons.search_off_rounded,
            title: 'No matches',
            description: 'Try a different keyword or switch collection.',
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: results.length,
          separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
          itemBuilder: (context, index) {
            final hadith = results[index];
            return PremiumCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              onTap: () => context.pushHadithDetail(collectionId, hadith.hadithNumber),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HighlightedText(
                    text: hadith.translationText,
                    query: query,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  HighlightedText(
                    text: '${hadith.referenceNumber} · ${hadith.bookName}',
                    query: query,
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
