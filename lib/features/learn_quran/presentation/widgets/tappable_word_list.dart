import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/reading_word.dart';
import '../providers/local_audio_player_provider.dart';

/// Wraps a line/passage's [words] as tappable chips; tapping one plays its
/// reference audio (if bundled) and expands a small card underneath with
/// its transliteration/translation. Shared by Interactive Reading (Module 7)
/// and Learn Surahs (Module 8), which both break text into [ReadingWord]s.
class TappableWordList extends ConsumerStatefulWidget {
  final List<ReadingWord> words;

  const TappableWordList({super.key, required this.words});

  @override
  ConsumerState<TappableWordList> createState() => _TappableWordListState();
}

class _TappableWordListState extends ConsumerState<TappableWordList> {
  ReadingWord? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final audioState = ref.watch(localAudioPlayerProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: widget.words.map((word) {
            final isSelected = _selected?.id == word.id;
            return Material(
              color: isSelected ? theme.colorScheme.primaryContainer : theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() => _selected = word);
                  ref.read(localAudioPlayerProvider.notifier).play(word.audioAssetPath);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: Text(word.arabic, style: theme.textTheme.titleLarge),
                ),
              ),
            );
          }).toList(),
        ),
        if (_selected != null) ...[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_selected!.transliteration,
                            style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                        Text(_selected!.translation,
                            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                  if (audioState.assetPath == _selected!.audioAssetPath && audioState.error != null)
                    Tooltip(
                      message: audioState.error!,
                      child: Icon(Icons.volume_off_rounded, size: 18, color: theme.colorScheme.error),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
