import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/harakat_providers.dart';

/// Module 3 grid: all 9 harakat (diacritics).
class HarakatListScreen extends ConsumerWidget {
  const HarakatListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final harakat = ref.watch(allHarakatProvider);
    final progress = ref.watch(harakatProgressProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Harakat')),
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: harakat.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.9,
          ),
          itemBuilder: (context, index) {
            final mark = harakat[index];
            final isCompleted = progress[harakatLessonId(mark.id)]?.status == LessonStatus.completed;
            return Material(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(18),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => context.pushLearnQuranHarakatLesson(mark.id),
                child: Stack(
                  children: [
                    Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(mark.exampleLetterCombination,
                              style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                          const SizedBox(height: 4),
                          Text(mark.name, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                    if (isCompleted)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Icon(Icons.check_circle_rounded, size: 18, color: theme.colorScheme.primary),
                      ),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 250.ms, delay: (30 * index).ms);
          },
        ),
      ),
    );
  }
}
