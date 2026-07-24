import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../common/widgets/premium_empty_state.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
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
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(category.label)),
      body: entries.isEmpty
          ? PremiumEmptyState(
              icon: Icons.menu_book_outlined,
              title: 'No entries yet',
              description:
                  'There are no indexed entries in this category right now.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.md),
                  child: PremiumCard(
                    padding: EdgeInsets.zero,
                    child: Theme(
                      data: theme.copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        childrenPadding: const EdgeInsets.only(
                          bottom: AppSpacing.sm,
                        ),
                        title: Text(
                          entry.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            entry.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        children: [
                          for (final ref_ in entry.verses)
                            ListTile(
                              leading: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary
                                      .withValues(alpha: 0.1),
                                  borderRadius: AppRadius.smRadius,
                                ),
                                child: Icon(
                                  Icons.menu_book_outlined,
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              title: Text(
                                '${ref_.surahNameEnglish} : ${ref_.ayahNumberInSurah}',
                                style: theme.textTheme.bodyMedium,
                              ),
                              trailing: Icon(
                                Icons.chevron_right,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              onTap: () =>
                                  context.pushSurah(ref_.surahNumber),
                            ),
                        ],
                      ),
                    ),
                  ),
                )
                    .animate(delay: Duration(milliseconds: 30 * index))
                    .fadeIn(duration: const Duration(milliseconds: 250))
                    .slideY(begin: 0.05, end: 0);
              },
            ),
    );
  }
}
