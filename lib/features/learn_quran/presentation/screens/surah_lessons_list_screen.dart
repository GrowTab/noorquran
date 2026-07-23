import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/surah_lessons_providers.dart';

/// Module 8: list of the 4 short Surahs, each broken into line-by-line
/// lessons in [SurahLessonDetailScreen].
class SurahLessonsListScreen extends ConsumerWidget {
  const SurahLessonsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahs = ref.watch(allSurahLessonsProvider);
    final progress = ref.watch(surahLessonsProgressProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Short Surahs')),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: surahs.length,
          itemBuilder: (context, index) {
            final surah = surahs[index];
            final completedLines = surah.lines
                .where((line) => progress[surahLineLessonId(surah.id, line.id)]?.status == LessonStatus.completed)
                .length;
            final allDone = completedLines == surah.lines.length;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.auto_stories_rounded)),
                title: Text(surah.name),
                subtitle: Text('$completedLines / ${surah.lines.length} lines learned'),
                trailing: allDone
                    ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () => context.pushLearnQuranSurahDetail(surah.id),
              ),
            ).animate().fadeIn(duration: 250.ms, delay: (30 * index).ms);
          },
        ),
      ),
    );
  }
}
