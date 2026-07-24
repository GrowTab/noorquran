import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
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
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: QuranIndexCategory.values.length,
        itemBuilder: (context, index) {
          final category = QuranIndexCategory.values[index];
          final count = entries.where((e) => e.category == category).length;
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: PremiumCard(
              onTap: () => context.pushQuranIndexCategory(category.name),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: AppRadius.mdRadius,
                    ),
                    child: Icon(
                      _kCategoryIcons[category],
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      category.label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest,
                      borderRadius: AppRadius.smRadius,
                    ),
                    child: Text(
                      '$count',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.chevron_right,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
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
