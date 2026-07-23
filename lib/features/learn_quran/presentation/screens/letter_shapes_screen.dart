import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/arabic_letter.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/alphabet_providers.dart';
import '../providers/letter_shapes_providers.dart';

/// Module 2: shows all 4 positional forms of a letter large, then a small
/// "recognition practice" mini-quiz — show one form glyph, ask which
/// position it is (isolated/beginning/middle/end).
class LetterShapesScreen extends ConsumerStatefulWidget {
  const LetterShapesScreen({super.key});

  @override
  ConsumerState<LetterShapesScreen> createState() => _LetterShapesScreenState();
}

class _LetterShapesScreenState extends ConsumerState<LetterShapesScreen> {
  int _index = 0;
  bool _showQuiz = false;
  String? _quizPosition;
  String? _selectedAnswer;
  bool? _isCorrect;
  final _rand = Random();

  void _startQuiz(ArabicLetter letter) {
    const positions = ['Isolated', 'Beginning', 'Middle', 'End'];
    setState(() {
      _showQuiz = true;
      _quizPosition = positions[_rand.nextInt(positions.length)];
      _selectedAnswer = null;
      _isCorrect = null;
    });
  }

  String _glyphFor(ArabicLetter letter, String position) {
    switch (position) {
      case 'Isolated':
        return letter.forms.isolated;
      case 'Beginning':
        return letter.forms.beginning;
      case 'Middle':
        return letter.forms.middle;
      default:
        return letter.forms.end;
    }
  }

  Future<void> _answer(ArabicLetter letter, String choice) async {
    if (_selectedAnswer != null) return;
    final correct = choice == _quizPosition;
    setState(() {
      _selectedAnswer = choice;
      _isCorrect = correct;
    });
    if (correct) {
      await ref.read(recordLessonCompletionProvider).call(
            letterShapesLessonId(letter.id),
            LearnQuranModuleType.letterShapes,
            xpEarned: kLetterShapesLessonXp,
          );
      ref.invalidate(letterShapesProgressProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final letters = ref.watch(arabicLettersProvider);
    final progress = ref.watch(letterShapesProgressProvider);
    final theme = Theme.of(context);
    final letter = letters[_index.clamp(0, letters.length - 1)];
    final isCompleted = progress[letterShapesLessonId(letter.id)]?.status == LessonStatus.completed;

    return Scaffold(
      appBar: AppBar(title: const Text('Letter Shapes')),
      body: SafeArea(
        child: ListView(
          key: ValueKey(letter.id),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(
              child: Text('${letter.name} · ${letter.transliteration}',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            ),
            if (isCompleted)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Chip(
                    avatar: const Icon(Icons.check_circle_rounded, size: 16),
                    label: const Text('Completed'),
                  ),
                ),
              ),
            const SizedBox(height: 20),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                _ShapeCard(label: 'Isolated', glyph: letter.forms.isolated),
                _ShapeCard(label: 'Beginning', glyph: letter.forms.beginning),
                _ShapeCard(label: 'Middle', glyph: letter.forms.middle),
                _ShapeCard(label: 'End', glyph: letter.forms.end),
              ],
            ).animate().fadeIn(duration: 300.ms),
            const SizedBox(height: 24),
            if (!_showQuiz)
              FilledButton.icon(
                onPressed: () => _startQuiz(letter),
                icon: const Icon(Icons.quiz_outlined),
                label: const Text('Recognition Practice'),
              )
            else
              _QuizCard(
                glyph: _glyphFor(letter, _quizPosition!),
                selected: _selectedAnswer,
                isCorrect: _isCorrect,
                onAnswer: (choice) => _answer(letter, choice),
                onNext: () => _startQuiz(letter),
              ),
            const SizedBox(height: 28),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _index > 0
                        ? () => setState(() {
                              _index--;
                              _showQuiz = false;
                            })
                        : null,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _index < letters.length - 1
                        ? () => setState(() {
                              _index++;
                              _showQuiz = false;
                            })
                        : null,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: const Text('Next'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShapeCard extends StatelessWidget {
  final String label;
  final String glyph;

  const _ShapeCard({required this.label, required this.glyph});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(glyph, style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            Text(label, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _QuizCard extends StatelessWidget {
  final String glyph;
  final String? selected;
  final bool? isCorrect;
  final ValueChanged<String> onAnswer;
  final VoidCallback onNext;

  const _QuizCard({
    required this.glyph,
    required this.selected,
    required this.isCorrect,
    required this.onAnswer,
    required this.onNext,
  });

  static const _positions = ['Isolated', 'Beginning', 'Middle', 'End'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Which position is this form?', style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Text(glyph, style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: _positions.map((p) {
                final isSelected = selected == p;
                final showCorrectness = selected != null;
                Color? color;
                if (showCorrectness && isSelected) {
                  color = (isCorrect ?? false) ? Colors.green : Colors.red;
                }
                return ChoiceChip(
                  label: Text(p),
                  selected: isSelected,
                  selectedColor: color?.withValues(alpha: 0.3),
                  onSelected: selected == null ? (_) => onAnswer(p) : null,
                );
              }).toList(),
            ),
            if (selected != null) ...[
              const SizedBox(height: 12),
              Text(
                (isCorrect ?? false) ? 'Correct!' : 'Not quite — keep practicing.',
                style: TextStyle(color: (isCorrect ?? false) ? Colors.green : Colors.red, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              TextButton(onPressed: onNext, child: const Text('Try another')),
            ],
          ],
        ),
      ),
    );
  }
}
