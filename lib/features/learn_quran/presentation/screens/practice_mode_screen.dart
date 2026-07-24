import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/arabic_letter.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/alphabet_providers.dart';
import '../providers/local_audio_player_provider.dart';
import '../providers/mic_recorder_provider.dart';
import '../providers/practice_mode_providers.dart';

enum _SelfRating { needsWork, good, great }

/// Module 9: free-practice loop over random letters — play reference,
/// record yourself, self-rate by ear (no automated scoring, same as
/// Pronunciation Practice), then move to another random letter.
class PracticeModeScreen extends ConsumerStatefulWidget {
  const PracticeModeScreen({super.key});

  @override
  ConsumerState<PracticeModeScreen> createState() => _PracticeModeScreenState();
}

class _PracticeModeScreenState extends ConsumerState<PracticeModeScreen> {
  final _rand = Random();
  ArabicLetter? _current;

  ArabicLetter _pickNext(List<ArabicLetter> letters) {
    if (letters.length == 1) return letters.first;
    ArabicLetter next;
    do {
      next = letters[_rand.nextInt(letters.length)];
    } while (next.id == _current?.id);
    return next;
  }

  Future<void> _rate(_SelfRating rating) async {
    final letters = ref.read(arabicLettersProvider);
    final letter = _current ?? _pickNext(letters);

    final stats = ref.read(practiceStatsProvider);
    final updated = stats.copyWith(
      practiceSessionsCompleted: stats.practiceSessionsCompleted + 1,
      needsWorkCount: stats.needsWorkCount + (rating == _SelfRating.needsWork ? 1 : 0),
      goodCount: stats.goodCount + (rating == _SelfRating.good ? 1 : 0),
      greatCount: stats.greatCount + (rating == _SelfRating.great ? 1 : 0),
    );
    await ref.read(learnQuranRepositoryProvider).updatePracticeStats(updated);
    await ref.read(recordLessonCompletionProvider).call(
          practiceLessonId(letter.id),
          LearnQuranModuleType.practice,
          xpEarned: kPracticeSessionXp,
        );
    ref.invalidate(practiceStatsProvider);

    ref.read(micRecorderProvider.notifier).reset();
    setState(() => _current = _pickNext(letters));
  }

  @override
  Widget build(BuildContext context) {
    final letters = ref.watch(arabicLettersProvider);
    final letter = _current ??= _pickNext(letters);
    final audioState = ref.watch(localAudioPlayerProvider);
    final micState = ref.watch(micRecorderProvider);
    final stats = ref.watch(practiceStatsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Practice Mode')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(
              child: Text(
                '${stats.practiceSessionsCompleted} letters practiced',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: Text(letter.letter, style: theme.textTheme.displayLarge?.copyWith(fontSize: 96)),
            ),
            Center(child: Text('${letter.name} · ${letter.transliteration}', style: theme.textTheme.titleMedium)),
            const SizedBox(height: 20),
            Center(
              child: FilledButton.icon(
                onPressed: audioState.assetPath == letter.audioAssetPath && audioState.isLoading
                    ? null
                    : () => ref.read(localAudioPlayerProvider.notifier).play(letter.audioAssetPath),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Play Reference'),
              ),
            ),
            if (audioState.assetPath == letter.audioAssetPath && audioState.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(child: Text(audioState.error!, style: TextStyle(color: theme.colorScheme.error))),
              ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: () {
                            if (micState.isRecording) {
                              ref.read(micRecorderProvider.notifier).stopRecording();
                            } else {
                              ref.read(micRecorderProvider.notifier).startRecording(letter.id);
                            }
                          },
                          icon: Icon(micState.isRecording ? Icons.stop_circle_rounded : Icons.mic_rounded),
                          label: Text(micState.isRecording ? 'Stop' : 'Record'),
                        ),
                        if (micState.recordedFilePath != null) ...[
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: () => ref.read(localAudioPlayerProvider.notifier).play(micState.recordedFilePath!),
                            icon: const Icon(Icons.replay_rounded),
                            label: const Text('Play Mine'),
                          ),
                        ],
                      ],
                    ),
                    if (micState.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(micState.error!, style: TextStyle(color: theme.colorScheme.error, fontSize: 13)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text('How did that sound?', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(onPressed: () => _rate(_SelfRating.needsWork), child: const Text('Needs work')),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(onPressed: () => _rate(_SelfRating.good), child: const Text('Good')),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(onPressed: () => _rate(_SelfRating.great), child: const Text('Great')),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  ref.read(micRecorderProvider.notifier).reset();
                  setState(() => _current = _pickNext(letters));
                },
                icon: const Icon(Icons.skip_next_rounded),
                label: const Text('Skip to another letter'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
