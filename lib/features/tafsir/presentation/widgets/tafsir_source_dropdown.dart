import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/tafsir_source.dart';

/// Lets the user switch between authentic Tafsir collections (Ibn Kathir,
/// As-Sa'di, Al-Jalalayn, etc. — whichever the API currently exposes).
class TafsirSourceDropdown extends StatelessWidget {
  final List<TafsirSource> sources;
  final int? selectedId;
  final ValueChanged<int> onChanged;

  const TafsirSourceDropdown({
    super.key,
    required this.sources,
    required this.selectedId,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final validId = sources.any((s) => s.id == selectedId) ? selectedId : sources.first.id;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHigh.withValues(alpha: isDark ? 0.7 : 1),
        borderRadius: AppRadius.mdRadius,
        border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: validId,
          isExpanded: true,
          icon: const Icon(Icons.expand_more),
          items: sources
              .map(
                (source) => DropdownMenuItem(
                  value: source.id,
                  child: Text(
                    '${source.name} — ${source.authorName}',
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) onChanged(value);
          },
        ),
      ),
    );
  }
}
