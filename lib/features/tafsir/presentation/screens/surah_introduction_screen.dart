import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../providers/tafsir_providers.dart';

/// Full background/introduction for a Surah: meaning of the name,
/// Makki/Madani classification, revelation order, and the editorial
/// overview quran.com publishes — all clearly attributed, with an explicit
/// "unavailable" message for any field the API doesn't provide.
class SurahIntroductionScreen extends ConsumerWidget {
  final int surahNumber;

  const SurahIntroductionScreen({super.key, required this.surahNumber});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final introAsync = ref.watch(surahIntroductionProvider(surahNumber));

    return Scaffold(
      appBar: AppBar(title: const Text('Surah Introduction')),
      body: introAsync.when(
        data: (intro) {
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PremiumCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.xl,
                    horizontal: AppSpacing.lg,
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primary.withValues(alpha: isDark ? 0.28 : 0.12),
                      AppColors.secondary.withValues(alpha: isDark ? 0.2 : 0.08),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        intro.nameArabic,
                        style: AppTextStyles.arabicAyah(fontSize: 44, height: 1.3),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${intro.nameSimple} — ${intro.translatedName}',
                        style: theme.textTheme.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: [
                          _InfoChip(label: intro.isMakki ? 'Makki' : 'Madani'),
                          _InfoChip(label: 'Revelation order: ${intro.revelationOrder}'),
                          _InfoChip(label: '${intro.versesCount} verses'),
                        ],
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.06, end: 0),
                const SizedBox(height: AppSpacing.xl),
                Text('Overview', style: theme.textTheme.headlineSmall)
                    .animate()
                    .fadeIn(duration: 250.ms, delay: 80.ms)
                    .slideY(begin: 0.06, end: 0),
                const SizedBox(height: AppSpacing.sm),
                PremiumCard(
                  child: Text(
                    intro.shortOverview?.isNotEmpty == true
                        ? intro.shortOverview!
                        : (intro.overviewHtml != null
                            ? _stripHtml(intro.overviewHtml!)
                            : 'No authentic overview is available for this Surah from the current source.'),
                    style: theme.textTheme.bodyLarge?.copyWith(height: 1.6),
                  ),
                ).animate().fadeIn(duration: 250.ms, delay: 120.ms).slideY(begin: 0.06, end: 0),
                const SizedBox(height: AppSpacing.xl),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.08),
                    borderRadius: AppRadius.smRadius,
                  ),
                  child: Text(
                    'Source: ${intro.source}',
                    style: theme.textTheme.labelLarge?.copyWith(color: AppColors.primary),
                  ),
                ).animate().fadeIn(duration: 250.ms, delay: 160.ms),
              ],
            ),
          );
        },
        loading: () => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSkeleton(height: 200, borderRadius: AppRadius.lgRadius),
              const SizedBox(height: AppSpacing.xl),
              const AppSkeleton(height: 24, width: 140),
              const SizedBox(height: AppSpacing.sm),
              AppSkeleton(height: 140, borderRadius: AppRadius.lgRadius),
            ],
          ),
        ),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load this Surah\'s introduction. Check your connection.',
          onRetry: () => ref.invalidate(surahIntroductionProvider(surahNumber)),
        ),
      ),
    );
  }

  static String _stripHtml(String html) => html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
}

class _InfoChip extends StatelessWidget {
  final String label;

  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: isDark ? 0.4 : 0.8),
        borderRadius: AppRadius.smRadius,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(color: AppColors.primary),
      ),
    );
  }
}
