import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/bookmarked_ayah.dart';

class BookmarkedAyahTile extends StatelessWidget {
  final BookmarkedAyah ayah;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const BookmarkedAyahTile({super.key, required this.ayah, required this.onTap, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Dismissible(
      key: ValueKey(ayah.globalAyahNumber),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onRemove(),
      background: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        decoration: BoxDecoration(color: theme.colorScheme.error, borderRadius: AppRadius.lgRadius),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: AppRadius.lgRadius,
          border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.06)),
          boxShadow: AppShadows.card(dark: isDark),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: AppRadius.lgRadius,
          child: InkWell(
            borderRadius: AppRadius.lgRadius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.08),
                          borderRadius: AppRadius.smRadius,
                        ),
                        child: Text(
                          '${ayah.surahNameEnglish} : ${ayah.ayahNumberInSurah}',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.bookmark, size: 18, color: AppColors.accentGold),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    ayah.arabicText,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.arabicAyah(fontSize: 22),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    ayah.translationText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
