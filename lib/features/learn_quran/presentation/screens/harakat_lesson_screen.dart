import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/harakat_mark.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/harakat_providers.dart';
import '../providers/local_audio_player_provider.dart';

/// Mirrors [AlphabetLessonScreen]'s structure: symbol + audio + example word,
/// followed by a short multiple-choice exercise set before marking complete.
class HarakatLessonScreen extends ConsumerStatefulWidget {
  final String harakatId;

  const HarakatLessonScreen({super.key, required this.harakatId});

  @override
  ConsumerState<HarakatLessonScreen> createState() => _HarakatLessonScreenState();
}

class _HarakatLessonScreenState extends ConsumerState<HarakatLessonScreen> {
  bool _showExercise = false;
  int _questionIndex = 0;
  int _correctCount = 0;
  String? _selected;
  late List<HarakatMark> _all;
  late List<HarakatMark> _questionSet;
  final _rand = Random();

  void _prepareExercise(List<HarakatMark> all, HarakatMark current) {
    _all = all;
    final others = all.where((m) => m.id != current.id).toList()..shuffle(_rand);
    _questionSet = [current, ...others.take(3)]..shuffle(_rand);
  }

  Future<void> _finish(HarakatMark mark) async {
    await ref.read(recordLessonCompletionProvider).call(
          harakatLessonId(mark.id),
          LearnQuranModuleType.harakat,
          xpEarned: kHarakatLessonXp,
        );
    ref.invalidate(harakatProgressProvider);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final allHarakat = ref.watch(allHarakatProvider);
    final mark = allHarakat.firstWhere(
      (m) => m.id == widget.harakatId,
      orElse: () => allHarakat.first,
    );
    final audioState = ref.watch(localAudioPlayerProvider);
    final theme = Theme.of(context);

    if (_showExercise) {
      return _buildExercise(context, theme, mark);
    }

    return Scaffold(
      appBar: AppBar(title: Text(mark.name)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(
              child: Text(
                mark.exampleLetterCombination,
                style: theme.textTheme.displayLarge?.copyWith(fontSize: 96, fontWeight: FontWeight.w700),
              ),
            ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.85, 0.85), end: const Offset(1, 1)),
            const SizedBox(height: 8),
            Center(child: Text(mark.name, style: theme.textTheme.titleMedium)),
            const SizedBox(height: 20),
            Center(
              child: FilledButton.icon(
                onPressed: audioState.isLoading
                    ? null
                    : () => ref.read(localAudioPlayerProvider.notifier).play(mark.audioAssetPath),
                icon: audioState.isLoading && audioState.assetPath == mark.audioAssetPath
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : Icon(audioState.isPlaying && audioState.assetPath == mark.audioAssetPath
                        ? Icons.volume_up_rounded
                        : Icons.play_arrow_rounded),
                label: const Text('Play Sound'),
              ),
            ),
            if (audioState.assetPath == mark.audioAssetPath && audioState.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(
                  child: Text(audioState.error!, style: TextStyle(color: theme.colorScheme.error, fontSize: 13)),
                ),
              ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('How it sounds', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(mark.soundDescription, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Example Word', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(mark.exampleWordArabic, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(mark.exampleWordTransliteration, style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                    Text(mark.exampleWordTranslation, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () {
                _prepareExercise(allHarakat, mark);
                setState(() {
                  _showExercise = true;
                  _questionIndex = 0;
                  _correctCount = 0;
                  _selected = null;
                });
              },
              icon: const Icon(Icons.quiz_outlined),
              label: const Text('Start Exercises'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExercise(BuildContext context, ThemeData theme, HarakatMark mark) {
    if (_questionIndex >= _questionSet.length) {
      return Scaffold(
        appBar: AppBar(title: Text(mark.name)),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.emoji_events_rounded, size: 64, color: Colors.amber),
                  const SizedBox(height: 12),
                  Text('$_correctCount / ${_questionSet.length} correct', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: () => _finish(mark),
                    icon: const Icon(Icons.check_circle_outline_rounded),
                    label: Text('Mark as learned (+$kHarakatLessonXp XP)'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final question = _questionSet[_questionIndex];
    final options = ([question, ..._all.where((m) => m.id != question.id).toList()..shuffle(_rand)])
        .take(4)
        .toList()
      ..shuffle(_rand);

    return Scaffold(
      appBar: AppBar(title: Text('Exercise ${_questionIndex + 1}/${_questionSet.length}')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text('Which harakat is this sound / symbol?', style: theme.textTheme.titleMedium),
              const SizedBox(height: 20),
              Text(question.exampleLetterCombination, style: theme.textTheme.displayMedium),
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
                              if (opt.id == question.id) _correctCount++;
                            });
                          }
                        : null,
                    child: Text(opt.name),
                  ),
                );
              }),
              const Spacer(),
              if (_selected != null)
                FilledButton(
                  onPressed: () => setState(() {
                    _questionIndex++;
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
