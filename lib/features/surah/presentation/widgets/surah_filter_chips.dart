import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../providers/surah_providers.dart';

/// Revelation-place filter row (All / Makki / Madani) plus a Juz shortcut
/// that opens the existing Juz Index feature.
class SurahFilterChips extends ConsumerWidget {
  const SurahFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(surahRevelationFilterProvider);
    final theme = Theme.of(context);

    Widget chip({
      required String label,
      required bool isSelected,
      required VoidCallback onTap,
    }) {
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: ChoiceChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (_) => onTap(),
          showCheckmark: false,
          labelStyle: theme.textTheme.labelLarge?.copyWith(
            color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
            fontWeight: FontWeight.w600,
          ),
          selectedColor: theme.colorScheme.primary,
          backgroundColor: theme.colorScheme.surfaceContainerHigh,
          side: BorderSide.none,
          shape: const StadiumBorder(),
        ),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          chip(
            label: 'All',
            isSelected: selected == SurahRevelationFilter.all,
            onTap: () => ref.read(surahRevelationFilterProvider.notifier).state = SurahRevelationFilter.all,
          ),
          chip(
            label: 'Makki',
            isSelected: selected == SurahRevelationFilter.makki,
            onTap: () => ref.read(surahRevelationFilterProvider.notifier).state = SurahRevelationFilter.makki,
          ),
          chip(
            label: 'Madani',
            isSelected: selected == SurahRevelationFilter.madani,
            onTap: () => ref.read(surahRevelationFilterProvider.notifier).state = SurahRevelationFilter.madani,
          ),
          chip(
            label: 'Juz',
            isSelected: false,
            onTap: () => context.pushJuzList(),
          ),
        ],
      ),
    );
  }
}
