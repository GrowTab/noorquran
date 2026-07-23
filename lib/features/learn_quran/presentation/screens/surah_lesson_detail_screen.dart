import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/surah_lesson_line.dart';
import '../providers/local_audio_player_provider.dart';
import '../providers/surah_lessons_providers.dart';
import '../widgets/tappable_word_list.dart';

/// Module 8 detail screen: every line of one short Surah, each with its
/// own audio, word-by-word breakdown, and per-line "mark as learned".
class SurahLessonDetailScreen extends ConsumerWidget {
  final String surahId;

  const SurahLessonDetailScreen({super.key, required this.surahId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final surahs = ref.watch(allSurahLessonsProvider);
    final surah = surahs.firstWhere((s) => s.id == surahId, orElse: () => surahs.first);
    final progress = ref.watch(surahLessonsProgressProvider);
    final audioState = ref.watch(localAudioPlayerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(surah.name)),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          itemCount: surah.lines.length,
          itemBuilder: (context, index) {
            final line = surah.lines[index];
            final isCompleted =
                progress[surahLineLessonId(surah.id, line.id)]?.status == LessonStatus.completed;
            return _LineCard(
              surahId: surah.id,
              line: line,
              index: index,
              isCompleted: isCompleted,
              audioState: audioState,
            );
          },
        ),
      ),
    );
  }
}

class _LineCard extends ConsumerStatefulWidget {
  final String surahId;
  final SurahLessonLine line;
  final int index;
  final bool isCompleted;
  final LocalAudioPlayerState audioState;

  const _LineCard({
    required this.surahId,
    required this.line,
    required this.index,
    required this.isCompleted,
    required this.audioState,
  });

  @override
  ConsumerState<_LineCard> createState() => _LineCardState();
}

class _LineCardState extends ConsumerState<_LineCard> {
  bool _marking = false;

  Future<void> _markLearned() async {
    if (_marking || widget.isCompleted) return;
    setState(() => _marking = true);
    await ref.read(recordLessonCompletionProvider).call(
          surahLineLessonId(widget.surahId, widget.line.id),
          LearnQuranModuleType.surahs,
          xpEarned: kSurahLineLessonXp,
        );
    ref.invalidate(surahLessonsProgressProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final line = widget.line;
    final isCurrent = widget.audioState.assetPath == line.audioAssetPath;

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Ayah ${widget.index + 1}',
                      style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
                ),
                if (widget.isCompleted) Icon(Icons.check_circle_rounded, color: theme.colorScheme.primary, size: 20),
              ],
            ),
            const SizedBox(height: 6),
            Text(line.arabic, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(line.transliteration, style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
            Text(line.translation, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: isCurrent && widget.audioState.isLoading
                  ? null
                  : () => ref.read(localAudioPlayerProvider.notifier).play(line.audioAssetPath),
              icon: isCurrent && widget.audioState.isLoading
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : Icon(isCurrent && widget.audioState.isPlaying ? Icons.volume_up_rounded : Icons.play_arrow_rounded),
              label: const Text('Play Line'),
            ),
            if (isCurrent && widget.audioState.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(widget.audioState.error!, style: TextStyle(color: theme.colorScheme.error, fontSize: 12)),
              ),
            const SizedBox(height: 12),
            TappableWordList(words: line.words),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: widget.isCompleted ? null : _markLearned,
                icon: const Icon(Icons.check_circle_outline_rounded),
                label: Text(widget.isCompleted ? 'Learned' : 'Mark as learned (+$kSurahLineLessonXp XP)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
