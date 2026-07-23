import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/reading_providers.dart';
import '../widgets/tappable_word_list.dart';

/// Module 7 detail screen: a passage's words, tappable one at a time for
/// audio + transliteration/translation (see [TappableWordList]).
class ReadingPassageScreen extends ConsumerStatefulWidget {
  final String passageId;

  const ReadingPassageScreen({super.key, required this.passageId});

  @override
  ConsumerState<ReadingPassageScreen> createState() => _ReadingPassageScreenState();
}

class _ReadingPassageScreenState extends ConsumerState<ReadingPassageScreen> {
  bool _marked = false;

  Future<void> _markRead(String passageId) async {
    if (_marked) return;
    _marked = true;
    await ref.read(recordLessonCompletionProvider).call(
          readingLessonId(passageId),
          LearnQuranModuleType.interactiveReading,
          xpEarned: kReadingLessonXp,
        );
    ref.invalidate(readingProgressProvider);
  }

  @override
  Widget build(BuildContext context) {
    final passages = ref.watch(allReadingPassagesProvider);
    final passage = passages.firstWhere((p) => p.id == widget.passageId, orElse: () => passages.first);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(passage.title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(
              'Tap any word to hear it and see its meaning.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: TappableWordList(words: passage.words),
              ),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () => _markRead(passage.id),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text('Mark as read (+$kReadingLessonXp XP)'),
            ),
          ],
        ),
      ),
    );
  }
}
