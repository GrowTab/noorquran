import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/alphabet_providers.dart';

/// Grid of all 28 Arabic alphabet letters. Tapping a tile opens its full
/// lesson; a small checkmark badge shows if that lesson is already
/// completed.
class AlphabetListScreen extends ConsumerWidget {
  const AlphabetListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final letters = ref.watch(arabicLettersProvider);
    final progress = ref.watch(alphabetLessonProgressProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Arabic Alphabet')),
      body: SafeArea(
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: letters.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.9,
          ),
          itemBuilder: (context, index) {
            final letter = letters[index];
            final isCompleted = progress[alphabetLessonId(letter.id)]?.status == LessonStatus.completed;
            return _LetterTile(
              letter: letter.letter,
              name: letter.name,
              transliteration: letter.transliteration,
              isCompleted: isCompleted,
              onTap: () {
                ref.read(currentLetterIndexProvider.notifier).setIndex(index);
                context.pushLearnQuranAlphabetLesson(letter.id);
              },
            ).animate().fadeIn(duration: 250.ms, delay: (20 * index).ms);
          },
        ),
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  final String letter;
  final String name;
  final String transliteration;
  final bool isCompleted;
  final VoidCallback onTap;

  const _LetterTile({
    required this.letter,
    required this.name,
    required this.transliteration,
    required this.isCompleted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Stack(
          children: [
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(letter, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(name, style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                  Text(transliteration, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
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
    );
  }
}
