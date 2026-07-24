import 'package:flutter/material.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/collection.dart';

class CollectionCard extends StatelessWidget {
  final Collection collection;
  final VoidCallback onTap;

  const CollectionCard({super.key, required this.collection, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return PremiumCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: collection.isPreset
                  ? AppColors.accentGold.withValues(alpha: isDark ? 0.16 : 0.12)
                  : AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              collection.isPreset ? Icons.folder_special_outlined : Icons.folder_outlined,
              color: collection.isPreset ? AppColors.accentGold : AppColors.primary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            collection.name,
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${collection.ayahs.length} ${collection.ayahs.length == 1 ? 'Ayah' : 'Ayahs'}',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}
