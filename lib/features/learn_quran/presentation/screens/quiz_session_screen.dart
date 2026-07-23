import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/quiz_result.dart';
import '../providers/alphabet_providers.dart';
import '../providers/harakat_providers.dart';
import '../providers/quiz_providers.dart';

class _QuizItem {
  final String id;
  final String prompt;
  final String label;

  const _QuizItem({required this.id, required this.prompt, required this.label});
}

const int _kQuestionCount = 10;

/// Module 11 session: a [_kQuestionCount]-question multiple-choice run over
/// either the Alphabet or Harakat dataset (the only two [QuizType]s with
/// real content today), ending in a [QuizResult] saved to history.
class QuizSessionScreen extends ConsumerStatefulWidget {
  final QuizType quizType;

  const QuizSessionScreen({super.key, required this.quizType});

  @override
  ConsumerState<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

class _QuizSessionScreenState extends ConsumerState<QuizSessionScreen> {
  final _rand = Random();
  List<_QuizItem>? _allItems;
  late List<_QuizItem> _questions;
  int _index = 0;
  int _correct = 0;
  String? _selected;
  bool _saved = false;

  List<_QuizItem> _loadItems() {
    if (widget.quizType == QuizType.harakatQuiz) {
      return ref
          .read(allHarakatProvider)
          .map((m) => _QuizItem(id: m.id, prompt: m.exampleLetterCombination, label: m.name))
          .toList();
    }
    return ref.read(arabicLettersProvider).map((l) => _QuizItem(id: l.id, prompt: l.letter, label: l.name)).toList();
  }

  @override
  void initState() {
    super.initState();
    _allItems = _loadItems();
    final shuffled = [..._allItems!]..shuffle(_rand);
    _questions = shuffled.take(_kQuestionCount).toList();
  }

  Future<void> _finish() async {
    if (_saved) return;
    _saved = true;
    await ref.read(learnQuranRepositoryProvider).saveQuizResult(
          QuizResult(
            id: 'quiz_${widget.quizType.name}_${DateTime.now().millisecondsSinceEpoch}',
            quizType: widget.quizType,
            score: _correct,
            totalQuestions: _questions.length,
            completedAt: DateTime.now(),
          ),
        );
    await ref.read(recordLessonCompletionProvider).call(
          quizLessonId(widget.quizType),
          LearnQuranModuleType.quiz,
          xpEarned: _correct * kQuizXpPerCorrectAnswer,
        );
    ref.invalidate(quizResultsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_index >= _questions.length) {
      _finish();
      return Scaffold(
        appBar: AppBar(title: Text(quizTypeLabel(widget.quizType))),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events_rounded, size: 64, color: Colors.amber),
                  const SizedBox(height: 12),
                  Text('$_correct / ${_questions.length} correct', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('+${_correct * kQuizXpPerCorrectAnswer} XP',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 20),
                  FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final question = _questions[_index];
    final others = _allItems!.where((i) => i.id != question.id).toList()..shuffle(_rand);
    final options = ([question, ...others.take(3)]..shuffle(_rand));

    return Scaffold(
      appBar: AppBar(title: Text('Question ${_index + 1}/${_questions.length}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text('What is this?', style: theme.textTheme.titleMedium),
              const SizedBox(height: 20),
              Text(question.prompt, style: theme.textTheme.displayMedium),
              const SizedBox(height: 24),
              ...options.map((opt) {
                final isSelected = _selected == opt.id;
                final showResult = _selected != null;
                Color? color;
                if (showResult && isSelected) {
                  color = opt.id == question.id ? Colors.green : Colors.red;
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      backgroundColor: color?.withValues(alpha: 0.15),
                      minimumSize: const Size.fromHeight(48),
                    ),
                    onPressed: _selected == null
                        ? () {
                            setState(() {
                              _selected = opt.id;
                              if (opt.id == question.id) _correct++;
                            });
                          }
                        : null,
                    child: Text(opt.label),
                  ),
                );
              }),
              const Spacer(),
              if (_selected != null)
                FilledButton(
                  onPressed: () => setState(() {
                    _index++;
                    _selected = null;
                  }),
                  child: const Text('Next'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
