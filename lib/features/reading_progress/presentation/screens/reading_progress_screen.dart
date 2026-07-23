import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/reading_progress_providers.dart';
import '../widgets/reading_calendar.dart';
import '../widgets/stat_tile.dart';

/// Reading Progress dashboard: streaks, completion percentage, today's
/// goal, and an activity calendar, per the spec's Reading Progress feature.
class ReadingProgressScreen extends ConsumerWidget {
  const ReadingProgressScreen({super.key});

  Future<void> _editGoal(BuildContext context, WidgetRef ref, int currentGoal) async {
    final controller = TextEditingController(text: currentGoal.toString());
    final value = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Daily Ayah Goal'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'Ayahs per day'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(int.tryParse(controller.text)),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (value != null && value > 0) {
      await ref.read(readingProgressNotifierProvider.notifier).setDailyGoal(value);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(readingStatsProvider);
    final progress = ref.watch(readingProgressNotifierProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reading Progress'),
        actions: [
          IconButton(
            tooltip: 'Edit daily goal',
            icon: const Icon(Icons.flag_outlined),
            onPressed: () => _editGoal(context, ref, stats.dailyGoal),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: theme.colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quran Completion',
                    style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: stats.completionPercentage,
                      minHeight: 10,
                      backgroundColor: theme.colorScheme.surface,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(stats.completionPercentage * 100).toStringAsFixed(1)}% · ${stats.totalAyahsRead} of 6236 Ayahs',
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              StatTile(icon: Icons.local_fire_department, value: '${stats.currentStreak}', label: 'Current Streak'),
              StatTile(icon: Icons.emoji_events_outlined, value: '${stats.longestStreak}', label: 'Longest Streak'),
              StatTile(
                icon: Icons.today_outlined,
                value: '${stats.todayAyahsRead} / ${stats.dailyGoal}',
                label: 'Today\'s Goal',
              ),
              StatTile(
                icon: Icons.menu_book_outlined,
                value: stats.lastCompletedJuz?.toString() ?? '—',
                label: 'Last Completed Juz',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Last 12 Weeks', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          ReadingCalendar(dailyLog: progress.dailyLog),
        ],
      ),
    );
  }
}
