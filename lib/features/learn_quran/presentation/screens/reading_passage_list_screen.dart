import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/reading_providers.dart';

/// Module 7: list of short reading passages, derived from Module 8's Surah
/// word lists (Al-Fatiha, An-Nas) per the datasource's shared-content note.
class ReadingPassageListScreen extends ConsumerWidget {
  const ReadingPassageListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final passages = ref.watch(allReadingPassagesProvider);
    final progress = ref.watch(readingProgressProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Interactive Reading')),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: passages.length,
          itemBuilder: (context, index) {
            final passage = passages[index];
            final isCompleted = progress[readingLessonId(passage.id)]?.status == LessonStatus.completed;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.menu_book_rounded)),
                title: Text(passage.title),
                subtitle: Text('${passage.words.length} words'),
                trailing: isCompleted
                    ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () => context.pushLearnQuranReadingDetail(passage.id),
              ),
            ).animate().fadeIn(duration: 250.ms, delay: (30 * index).ms);
          },
        ),
      ),
    );
  }
}
