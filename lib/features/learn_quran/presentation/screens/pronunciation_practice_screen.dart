import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/alphabet_providers.dart';
import '../providers/local_audio_player_provider.dart';
import '../providers/mic_recorder_provider.dart';

const int kPronunciationLessonXp = 10;

String pronunciationLessonId(String letterId) => 'pronunciation_$letterId';

/// Module 6: per-letter deep-dive framed around mouth/tongue articulation,
/// with reference audio + record-yourself "compare by ear" (no automated
/// pronunciation scoring — see [MicRecorderNotifier.stopRecording]).
class PronunciationPracticeScreen extends ConsumerStatefulWidget {
  const PronunciationPracticeScreen({super.key});

  @override
  ConsumerState<PronunciationPracticeScreen> createState() => _PronunciationPracticeScreenState();
}

class _PronunciationPracticeScreenState extends ConsumerState<PronunciationPracticeScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final letters = ref.watch(arabicLettersProvider);
    final letter = letters[_index.clamp(0, letters.length - 1)];
    final audioState = ref.watch(localAudioPlayerProvider);
    final micState = ref.watch(micRecorderProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Pronunciation Practice')),
      body: SafeArea(
        child: ListView(
          key: ValueKey(letter.id),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(
              child: Text(letter.letter, style: theme.textTheme.displayLarge?.copyWith(fontSize: 80)),
            ),
            Center(child: Text('${letter.name} · ${letter.transliteration}', style: theme.textTheme.titleMedium)),
            const SizedBox(height: 20),
            // Real mouth/tongue diagram assets are deferred — static
            // labeled placeholders stand in for now.
            _DiagramBox(icon: Icons.face_retouching_natural_outlined, label: 'Mouth position', body: letter.mouthPosition),
            const SizedBox(height: 12),
            _DiagramBox(icon: Icons.center_focus_strong_outlined, label: 'Tongue position', body: letter.tonguePosition),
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
                    Text('Record Yourself', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(
                      'Automated pronunciation scoring is not implemented yet — record yourself and compare by ear against the reference above.',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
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
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () async {
                await ref.read(recordLessonCompletionProvider).call(
                      pronunciationLessonId(letter.id),
                      LearnQuranModuleType.pronunciation,
                      xpEarned: kPronunciationLessonXp,
                    );
              },
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text('Mark as practiced (+$kPronunciationLessonXp XP)'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _index > 0
                        ? () {
                            ref.read(micRecorderProvider.notifier).reset();
                            setState(() => _index--);
                          }
                        : null,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _index < letters.length - 1
                        ? () {
                            ref.read(micRecorderProvider.notifier).reset();
                            setState(() => _index++);
                          }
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

class _DiagramBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final String body;

  const _DiagramBox({required this.icon, required this.label, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(body, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
