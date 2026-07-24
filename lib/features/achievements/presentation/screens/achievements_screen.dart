import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/achievements_providers.dart';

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

/// Gamification screen: every achievement, unlocked or locked, with when
/// it was earned.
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

    return Scaffold(
      appBar: AppBar(title: const Text('Achievements')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: LinearProgressIndicator(
              value: achievements.isEmpty ? 0 : unlockedCount / achievements.length,
              minHeight: 8,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('$unlockedCount / ${achievements.length} unlocked', style: theme.textTheme.bodyMedium),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: achievements.length,
              itemBuilder: (context, index) {
                final achievement = achievements[index];
                final icon = _kAchievementIcons[achievement.definition.id] ?? Icons.emoji_events_outlined;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: achievement.unlocked ? theme.colorScheme.primaryContainer : null,
                  child: ListTile(
                    leading: Icon(
                      icon,
                      color: achievement.unlocked ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.outline,
                    ),
                    title: Text(
                      achievement.definition.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: achievement.unlocked ? theme.colorScheme.onPrimaryContainer : null,
                      ),
                    ),
                    subtitle: Text(
                      achievement.unlocked && achievement.unlockedAt != null
                          ? '${achievement.definition.description} · Unlocked ${DateFormat.yMMMd().format(achievement.unlockedAt!)}'
                          : achievement.definition.description,
                    ),
                    trailing: Icon(
                      achievement.unlocked ? Icons.check_circle : Icons.lock_outline,
                      color: achievement.unlocked ? Colors.green : theme.colorScheme.outline,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
