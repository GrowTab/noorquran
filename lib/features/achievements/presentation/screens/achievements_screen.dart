import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../common/widgets/premium_empty_state.dart';
import '../../../../common/widgets/progress_ring.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/achievements_providers.dart';
import '../widgets/achievement_badge_card.dart';

const Map<String, IconData> _kAchievementIcons = {
  'first_ayah': Icons.emoji_events_outlined,
  'hundred_ayahs': Icons.local_fire_department_outlined,
  'thousand_ayahs': Icons.whatshot_outlined,
  'completed_quran': Icons.workspace_premium_outlined,
  'first_juz': Icons.stars_outlined,
  'streak_7': Icons.calendar_view_week_outlined,
  'streak_30': Icons.calendar_month_outlined,
  'first_bookmark': Icons.bookmark_outlined,
  'first_note': Icons.note_alt_outlined,
  'first_collection_ayah': Icons.folder_outlined,
  'first_memorized': Icons.school_outlined,
  'plan_completed': Icons.military_tech_outlined,
  'first_share': Icons.share_outlined,
  'learn_first_lesson': Icons.school_outlined,
  'learn_ten_lessons': Icons.menu_book_outlined,
  'learn_fifty_lessons': Icons.auto_stories_outlined,
  'learn_streak_7': Icons.local_fire_department_outlined,
  'learn_xp_500': Icons.bolt_outlined,
  'learn_perfect_quiz': Icons.emoji_events_outlined,
};

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(achievementsProvider.notifier).syncUnlocks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final achievements = ref.watch(achievementsProvider);
    final theme = Theme.of(context);
    final unlockedCount = achievements.where((a) => a.unlocked).length;
    final progress = achievements.isEmpty ? 0.0 : unlockedCount / achievements.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: achievements.isEmpty
          ? const PremiumEmptyState(
              icon: Icons.emoji_events_outlined,
              title: 'No Achievements Yet',
              description: 'Start reading, memorizing, and exploring the Quran to unlock badges here.',
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: [
                PremiumCard(
                  child: Row(
                    children: [
                      ProgressRing(
                        progress: progress,
                        size: 56,
                        strokeWidth: 5,
                        center: Text(
                          '${(progress * 100).round()}%',
                          style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Your Progress',
                              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              '$unlockedCount of ${achievements.length} unlocked',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0, duration: 300.ms),
                const SizedBox(height: AppSpacing.xxl),
                for (int index = 0; index < achievements.length; index++) ...[
                  if (index > 0) const SizedBox(height: AppSpacing.md),
                  AchievementBadgeCard(
                    achievement: achievements[index],
                    icon: _kAchievementIcons[achievements[index].definition.id] ?? Icons.emoji_events_outlined,
                  )
                      .animate()
                      .fadeIn(duration: 300.ms, delay: (40 * index).ms)
                      .slideY(begin: 0.05, end: 0, duration: 300.ms, delay: (40 * index).ms),
                ],
              ],
            ),
    );
  }
}
