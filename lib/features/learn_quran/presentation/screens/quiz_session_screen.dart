import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/quiz_result.dart';
import '../providers/alphabet_providers.dart';
import '../providers/harakat_providers.dart';
import '../providers/local_audio_player_provider.dart';
import '../providers/quiz_providers.dart';
import '../providers/reading_providers.dart';

class _QuizItem {
  final String id;
  final String prompt;
  final String label;
  final String? audioAssetPath;

  const _QuizItem({required this.id, required this.prompt, required this.label, this.audioAssetPath});
}

const int _kQuestionCount = 10;

/// Module 11 session: a [_kQuestionCount]-question multiple-choice run over
/// the Alphabet, Harakat, or reading-word dataset (the [QuizType]s with real
/// content today), ending in a [QuizResult] saved to history.
class QuizSessionScreen extends ConsumerStatefulWidget {
  final QuizType quizType;

  const QuizSessionScreen({super.key, required this.quizType});

  @override
  ConsumerState<QuizSessionScreen> createState() => _QuizSessionScreenState();
}

const int _kMatchingPairCount = 6;

class _MatchCard {
  final String pairId;
  final String text;
  final bool isPrompt;
  bool matched = false;

  _MatchCard({required this.pairId, required this.text, required this.isPrompt});
}

/// Module 11's Matching Game: tap a prompt (letter) and its label (name) to
/// pair them up. Ends once all [_kMatchingPairCount] pairs are matched.
class _MatchingGameScreen extends ConsumerStatefulWidget {
  const _MatchingGameScreen();

  @override
  ConsumerState<_MatchingGameScreen> createState() => _MatchingGameScreenState();
}

class _MatchingGameScreenState extends ConsumerState<_MatchingGameScreen> {
  final _rand = Random();
  late List<_MatchCard> _cards;
  late int _totalPairs;
  int _correctFirstTry = 0;
  int _matchedCount = 0;
  int? _firstSelectedIndex;
  Set<int> _wrongFlash = {};
  final Set<String> _wrongOnFirstTry = {};
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    final letters = [...ref.read(arabicLettersProvider)]..shuffle(_rand);
    final chosen = letters.take(_kMatchingPairCount).toList();
    _totalPairs = chosen.length;
    _cards = [
      for (final l in chosen) _MatchCard(pairId: l.id, text: l.letter, isPrompt: true),
      for (final l in chosen) _MatchCard(pairId: l.id, text: l.name, isPrompt: false),
    ]..shuffle(_rand);
  }

  Future<void> _finish() async {
    if (_saved) return;
    _saved = true;
    await ref.read(learnQuranRepositoryProvider).saveQuizResult(
          QuizResult(
            id: 'quiz_${QuizType.matchingGame.name}_${DateTime.now().millisecondsSinceEpoch}',
            quizType: QuizType.matchingGame,
            score: _correctFirstTry,
            totalQuestions: _totalPairs,
            completedAt: DateTime.now(),
          ),
        );
    await ref.read(recordLessonCompletionProvider).call(
          quizLessonId(QuizType.matchingGame),
          LearnQuranModuleType.quiz,
          xpEarned: _correctFirstTry * kQuizXpPerCorrectAnswer,
        );
    ref.invalidate(quizResultsProvider);
  }

  void _onTap(int index) {
    final card = _cards[index];
    if (card.matched || _wrongFlash.contains(index)) return;

    if (_firstSelectedIndex == null) {
      setState(() => _firstSelectedIndex = index);
      return;
    }
    if (_firstSelectedIndex == index) return;

    final first = _cards[_firstSelectedIndex!];
    if (first.isPrompt == card.isPrompt) {
      // Same column tapped twice — swap the selection instead of comparing.
      setState(() => _firstSelectedIndex = index);
      return;
    }

    if (first.pairId == card.pairId) {
      setState(() {
        first.matched = true;
        card.matched = true;
        _matchedCount++;
        if (!_wrongOnFirstTry.contains(first.pairId)) _correctFirstTry++;
        _firstSelectedIndex = null;
      });
    } else {
      _wrongOnFirstTry.add(first.pairId);
      _wrongOnFirstTry.add(card.pairId);
      setState(() => _wrongFlash = {_firstSelectedIndex!, index});
      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() {
          _wrongFlash = {};
          _firstSelectedIndex = null;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_matchedCount >= _totalPairs) {
      _finish();
      return Scaffold(
        appBar: AppBar(title: Text(quizTypeLabel(QuizType.matchingGame))),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events_rounded, size: 64, color: Colors.amber),
                  const SizedBox(height: 12),
                  Text('$_correctFirstTry / $_totalPairs matched first try', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text('+${_correctFirstTry * kQuizXpPerCorrectAnswer} XP',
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

    return Scaffold(
      appBar: AppBar(title: Text(quizTypeLabel(QuizType.matchingGame))),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.builder(
            itemCount: _cards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              final card = _cards[index];
              final isSelected = _firstSelectedIndex == index;
              final isWrong = _wrongFlash.contains(index);
              Color? color;
              if (card.matched) {
                color = Colors.green.withValues(alpha: 0.2);
              } else if (isWrong) {
                color = Colors.red.withValues(alpha: 0.2);
              } else if (isSelected) {
                color = theme.colorScheme.primaryContainer;
              }
              return Material(
                color: color ?? theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: card.matched ? null : () => _onTap(index),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        card.text,
                        textAlign: TextAlign.center,
                        style: card.isPrompt ? theme.textTheme.headlineSmall : theme.textTheme.bodyMedium,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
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
    switch (widget.quizType) {
      case QuizType.harakatQuiz:
        return ref
            .read(allHarakatProvider)
            .map((m) => _QuizItem(id: m.id, prompt: m.exampleLetterCombination, label: m.name))
            .toList();
      case QuizType.wordQuiz:
        final seen = <String>{};
        final items = <_QuizItem>[];
        for (final passage in ref.read(allReadingPassagesProvider)) {
          for (final word in passage.words) {
            if (!seen.add(word.arabic)) continue;
            items.add(_QuizItem(id: word.id, prompt: word.arabic, label: word.transliteration));
          }
        }
        return items;
      case QuizType.audioQuiz:
        return ref
            .read(arabicLettersProvider)
            .map((l) => _QuizItem(id: l.id, prompt: l.letter, label: l.name, audioAssetPath: l.audioAssetPath))
            .toList();
      case QuizType.letterRecognition:
      case QuizType.matchingGame:
      case QuizType.typingPractice:
        return ref.read(arabicLettersProvider).map((l) => _QuizItem(id: l.id, prompt: l.letter, label: l.name)).toList();
    }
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
    if (widget.quizType == QuizType.matchingGame) {
      return const _MatchingGameScreen();
    }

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
    final audioState = widget.quizType == QuizType.audioQuiz ? ref.watch(localAudioPlayerProvider) : null;
    final isAudioLoading =
        audioState != null && audioState.assetPath == question.audioAssetPath && audioState.isLoading;

    return Scaffold(
      appBar: AppBar(title: Text('Question ${_index + 1}/${_questions.length}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text(
                widget.quizType == QuizType.wordQuiz
                    ? 'What does this word mean/sound like?'
                    : widget.quizType == QuizType.audioQuiz
                        ? 'Listen and identify the letter'
                        : 'What is this?',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 20),
              if (widget.quizType == QuizType.audioQuiz && question.audioAssetPath != null) ...[
                FilledButton.icon(
                  onPressed: isAudioLoading
                      ? null
                      : () => ref.read(localAudioPlayerProvider.notifier).play(question.audioAssetPath!),
                  icon: isAudioLoading
                      ? const SizedBox(
                          width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.volume_up_rounded),
                  label: const Text('Play sound'),
                ),
                if (audioState?.assetPath == question.audioAssetPath && audioState?.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(audioState!.error!, style: TextStyle(color: theme.colorScheme.error)),
                  ),
              ] else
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
