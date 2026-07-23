import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/arabic_letter.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/alphabet_providers.dart';
import '../providers/local_audio_player_provider.dart';

/// Full single-letter Alphabet lesson: glyph + positional forms, name,
/// pronunciation guidance, replayable audio, a worked example word, and
/// Next/Previous navigation that marks the lesson complete.
class AlphabetLessonScreen extends ConsumerStatefulWidget {
  final String letterId;

  const AlphabetLessonScreen({super.key, required this.letterId});

  @override
  ConsumerState<AlphabetLessonScreen> createState() => _AlphabetLessonScreenState();
}

class _AlphabetLessonScreenState extends ConsumerState<AlphabetLessonScreen> {
  bool _markedThisVisit = false;

  @override
  void initState() {
    super.initState();
    final letters = ref.read(arabicLettersProvider);
    final index = letters.indexWhere((l) => l.id == widget.letterId);
    if (index != -1) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(currentLetterIndexProvider.notifier).setIndex(index);
      });
    }
  }

  Future<void> _markLearned(ArabicLetter letter) async {
    if (_markedThisVisit) return;
    _markedThisVisit = true;
    await ref.read(recordLessonCompletionProvider).call(
          alphabetLessonId(letter.id),
          LearnQuranModuleType.alphabet,
          xpEarned: kAlphabetLessonXp,
        );
    ref.invalidate(alphabetLessonProgressProvider);
  }

  @override
  Widget build(BuildContext context) {
    final letters = ref.watch(arabicLettersProvider);
    final index = ref.watch(currentLetterIndexProvider).clamp(0, letters.length - 1);
    final letter = letters[index];
    final audioState = ref.watch(localAudioPlayerProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(letter.name)),
      body: SafeArea(
        child: ListView(
          key: ValueKey(letter.id),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Center(
              child: Text(
                letter.letter,
                style: theme.textTheme.displayLarge?.copyWith(fontSize: 96, fontWeight: FontWeight.w700),
              ),
            ).animate().fadeIn(duration: 300.ms).scale(begin: const Offset(0.85, 0.85), end: const Offset(1, 1)),
            const SizedBox(height: 8),
            Center(
              child: Text(
                '${letter.name} · ${letter.transliteration}',
                style: theme.textTheme.titleMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            const SizedBox(height: 20),
            _AudioButton(letter: letter, audioState: audioState),
            const SizedBox(height: 24),
            Text('Positional Forms', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            // Stroke-order/writing-direction animation is deferred pending
            // animation assets — this is a simple static glyph display.
            const SizedBox(height: 10),
            _FormsRow(letter: letter),
            const SizedBox(height: 24),
            _InfoCard(
              icon: Icons.record_voice_over_outlined,
              title: 'How to pronounce it',
              body: letter.pronunciationDescription,
            ),
            const SizedBox(height: 12),
            _InfoCard(icon: Icons.face_retouching_natural_outlined, title: 'Mouth position', body: letter.mouthPosition),
            const SizedBox(height: 12),
            _InfoCard(icon: Icons.center_focus_strong_outlined, title: 'Tongue position', body: letter.tonguePosition),
            const SizedBox(height: 24),
            Text('Example Word', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(letter.exampleWordArabic, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text(letter.exampleWordTransliteration, style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                    Text(letter.exampleWordTranslation, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () => _markLearned(letter),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: const Text('Mark as learned (+$kAlphabetLessonXp XP)'),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: index > 0
                        ? () {
                            _markLearned(letter);
                            _markedThisVisit = false;
                            ref.read(currentLetterIndexProvider.notifier).previous();
                          }
                        : null,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Previous'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: index < letters.length - 1
                        ? () {
                            _markLearned(letter);
                            _markedThisVisit = false;
                            ref.read(currentLetterIndexProvider.notifier).next(letters.length);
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

class _AudioButton extends ConsumerWidget {
  final ArabicLetter letter;
  final LocalAudioPlayerState audioState;

  const _AudioButton({required this.letter, required this.audioState});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCurrent = audioState.assetPath == letter.audioAssetPath;
    final isLoading = isCurrent && audioState.isLoading;
    final isPlaying = isCurrent && audioState.isPlaying;

    return Column(
      children: [
        Center(
          child: FilledButton.icon(
            onPressed: isLoading
                ? null
                : () => ref.read(localAudioPlayerProvider.notifier).play(letter.audioAssetPath),
            icon: isLoading
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                : Icon(isPlaying ? Icons.volume_up_rounded : Icons.play_arrow_rounded),
            label: Text(isPlaying ? 'Playing…' : 'Play Sound'),
          ),
        ),
        if (isCurrent && audioState.error != null) ...[
          const SizedBox(height: 8),
          Center(
            child: Text(
              audioState.error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13),
            ),
          ),
        ],
      ],
    );
  }
}

class _FormsRow extends StatelessWidget {
  final ArabicLetter letter;

  const _FormsRow({required this.letter});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = {
      'Isolated': letter.forms.isolated,
      'Beginning': letter.forms.beginning,
      'Middle': letter.forms.middle,
      'End': letter.forms.end,
    };

    return Row(
      children: entries.entries
          .map(
            (e) => Expanded(
              child: Card(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    children: [
                      Text(e.value, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(e.key, style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _InfoCard({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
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
