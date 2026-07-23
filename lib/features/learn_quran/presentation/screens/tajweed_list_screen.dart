import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/tajweed_providers.dart';

/// Module 5: list of the 6 Tajweed rule cards.
class TajweedListScreen extends ConsumerWidget {
  const TajweedListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(allTajweedRulesProvider);
    final progress = ref.watch(tajweedProgressProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Tajweed Basics')),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: rules.length,
          itemBuilder: (context, index) {
            final rule = rules[index];
            final isCompleted = progress[tajweedLessonId(rule.id)]?.status == LessonStatus.completed;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                leading: CircleAvatar(child: Text(rule.name.substring(0, 1))),
                title: Text(rule.name),
                subtitle: Text(rule.category),
                trailing: isCompleted
                    ? Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary)
                    : const Icon(Icons.chevron_right_rounded),
                onTap: () => context.pushLearnQuranTajweedDetail(rule.id),
              ),
            ).animate().fadeIn(duration: 250.ms, delay: (30 * index).ms);
          },
        ),
      ),
    );
  }
}
