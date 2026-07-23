import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/lesson_progress.dart';
import '../../domain/entities/tajweed_rule.dart';
import '../providers/local_audio_player_provider.dart';
import '../providers/tajweed_providers.dart';

/// Module 5 detail screen: rule description, the example ayah with
/// highlighted letters, a reference audio button, and a second "with vs
/// without rule applied" comparison audio slot — both reuse
/// [localAudioPlayerProvider] and handle missing assets gracefully.
class TajweedRuleDetailScreen extends ConsumerStatefulWidget {
  final String ruleId;

  const TajweedRuleDetailScreen({super.key, required this.ruleId});

  @override
  ConsumerState<TajweedRuleDetailScreen> createState() => _TajweedRuleDetailScreenState();
}

class _TajweedRuleDetailScreenState extends ConsumerState<TajweedRuleDetailScreen> {
  bool _marked = false;

  Future<void> _markLearned(TajweedRule rule) async {
    if (_marked) return;
    _marked = true;
    await ref.read(recordLessonCompletionProvider).call(
          tajweedLessonId(rule.id),
          LearnQuranModuleType.tajweed,
          xpEarned: kTajweedLessonXp,
        );
    ref.invalidate(tajweedProgressProvider);
  }

  @override
  Widget build(BuildContext context) {
    final rules = ref.watch(allTajweedRulesProvider);
    final rule = rules.firstWhere((r) => r.id == widget.ruleId, orElse: () => rules.first);
    final theme = Theme.of(context);
    final audioState = ref.watch(localAudioPlayerProvider);

    final highlighted = rule.highlightedLetterIndices.toSet();
    final spans = <TextSpan>[];
    for (var i = 0; i < rule.exampleAyahArabic.length; i++) {
      spans.add(TextSpan(
        text: rule.exampleAyahArabic[i],
        style: highlighted.contains(i)
            ? TextStyle(color: theme.colorScheme.error, fontWeight: FontWeight.w800)
            : null,
      ));
    }

    return Scaffold(
      appBar: AppBar(title: Text(rule.name)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            Text(rule.category, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
            const SizedBox(height: 8),
            Text(rule.description, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('The Rule', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(rule.ruleExplanation, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text('Example Ayah', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(style: theme.textTheme.headlineSmall, children: spans),
                    ),
                    const SizedBox(height: 6),
                    Text(rule.exampleAyahTransliteration,
                        style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                    const SizedBox(height: 4),
                    Text('Highlighted letters show where this rule applies.',
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _AudioRow(
              label: 'Play Example',
              assetPath: rule.audioAssetPath,
              audioState: audioState,
            ),
            const SizedBox(height: 10),
            _AudioRow(
              label: 'With vs Without Rule Applied',
              assetPath: rule.comparisonAudioAssetPath,
              audioState: audioState,
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: () => _markLearned(rule),
              icon: const Icon(Icons.check_circle_outline_rounded),
              label: Text('Mark as learned (+$kTajweedLessonXp XP)'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AudioRow extends ConsumerWidget {
  final String label;
  final String assetPath;
  final LocalAudioPlayerState audioState;

  const _AudioRow({required this.label, required this.assetPath, required this.audioState});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isCurrent = audioState.assetPath == assetPath;
    final isLoading = isCurrent && audioState.isLoading;
    final isPlaying = isCurrent && audioState.isPlaying;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: isLoading ? null : () => ref.read(localAudioPlayerProvider.notifier).play(assetPath),
          icon: isLoading
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(isPlaying ? Icons.volume_up_rounded : Icons.play_arrow_rounded),
          label: Text(label),
        ),
        if (isCurrent && audioState.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(audioState.error!, style: TextStyle(color: theme.colorScheme.error, fontSize: 12)),
          ),
      ],
    );
  }
}
