import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../reader/presentation/providers/reader_providers.dart';
import '../../../word_audio/domain/arabic_word_utils.dart';
import '../../domain/recitation_compare.dart';
import '../providers/recitation_controller.dart';

class RecitationCheckerScreen extends ConsumerStatefulWidget {
  final int initialSurah;
  final int initialAyah;

  const RecitationCheckerScreen({super.key, this.initialSurah = 1, this.initialAyah = 2});

  @override
  ConsumerState<RecitationCheckerScreen> createState() => _RecitationCheckerScreenState();
}

class _RecitationCheckerScreenState extends ConsumerState<RecitationCheckerScreen> {
  late int _surah = widget.initialSurah;
  late int _ayah = widget.initialAyah;

  Color _color(BuildContext context, WordStatus s) => switch (s) {
        WordStatus.correct => Colors.green.shade600,
        WordStatus.close => Colors.orange.shade700,
        WordStatus.wrong => Colors.red.shade600,
        WordStatus.missed => Colors.red.shade600,
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surahs = ref.watch(surahListProvider);
    final detail = ref.watch(surahDetailProvider(_surah));
    final state = ref.watch(recitationControllerProvider);
    final controller = ref.read(recitationControllerProvider.notifier);

    final summary = surahs.valueOrNull?.where((s) => s.number == _surah).firstOrNull;
    final ayahCount = summary?.numberOfAyahs ?? 7;
    if (_ayah > ayahCount) _ayah = 1;

    List<String> expectedWords = const [];
    String? loadError;
    detail.when(
      data: (d) {
        final match = d.ayahs.where((a) => a.numberInSurah == _ayah).firstOrNull;
        if (match == null) {
          loadError = context.tr('This ayah could not be found.');
        } else {
          var words = splitArabicWords(match.arabicText);
          final skip = bismillahPrefixWordCount(words, surahNumber: _surah, ayahNumber: _ayah);
          expectedWords = words.sublist(skip);
        }
      },
      loading: () {},
      error: (_, _) => loadError = context.tr('Could not load this surah.'),
    );

    final listening = state.phase == RecitationPhase.listening;
    final result = state.result;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Recitation Checker'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: DropdownButtonFormField<int>(
                  value: _surah,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: context.tr('Surah')),
                  items: [
                    for (final s in surahs.valueOrNull ?? const [])
                      DropdownMenuItem(value: s.number, child: Text('${s.number}. ${s.nameEnglish}', overflow: TextOverflow.ellipsis)),
                    if (surahs.valueOrNull == null) DropdownMenuItem(value: _surah, child: Text('$_surah')),
                  ],
                  onChanged: listening
                      ? null
                      : (v) {
                          if (v == null) return;
                          controller.reset();
                          setState(() {
                            _surah = v;
                            _ayah = 1;
                          });
                        },
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                flex: 2,
                child: DropdownButtonFormField<int>(
                  value: _ayah,
                  decoration: InputDecoration(labelText: context.tr('Ayah')),
                  items: [for (var i = 1; i <= ayahCount; i++) DropdownMenuItem(value: i, child: Text('$i'))],
                  onChanged: listening
                      ? null
                      : (v) {
                          if (v == null) return;
                          controller.reset();
                          setState(() => _ayah = v);
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          PremiumCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: loadError != null
                ? Text(loadError!)
                : expectedWords.isEmpty
                    ? const Center(child: Padding(padding: EdgeInsets.all(AppSpacing.md), child: CircularProgressIndicator()))
                    : Directionality(
                        textDirection: TextDirection.rtl,
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 6,
                          alignment: WrapAlignment.center,
                          children: [
                            for (var i = 0; i < expectedWords.length; i++)
                              Text(
                                expectedWords[i],
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  height: 1.9,
                                  color: result != null && i < result.words.length ? _color(context, result.words[i].status) : null,
                                  decoration: result != null && i < result.words.length && result.words[i].status == WordStatus.missed
                                      ? TextDecoration.underline
                                      : null,
                                ),
                              ),
                          ],
                        ),
                      ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (state.phase == RecitationPhase.error)
            Text(
              context.tr('Could not listen. Check microphone permission and your internet connection, then try again.'),
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
            ),
          if (listening || state.heard.isNotEmpty) ...[
            Text(context.tr('Heard'), style: theme.textTheme.labelLarge),
            Text(state.heard.isEmpty ? '...' : state.heard, textDirection: TextDirection.rtl, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
          ],
          if (result != null) _ResultCard(result: result),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: FilledButton.icon(
              onPressed: expectedWords.isEmpty
                  ? null
                  : listening
                      ? controller.stop
                      : () => controller.start(expectedWords),
              icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded),
              label: Text(listening
                  ? context.tr('Stop and check')
                  : result != null
                      ? context.tr('Try again')
                      : context.tr('Start reciting')),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            context.tr('This checks whether you said the right words in order. It does not judge tajweed, and a phone speech engine can mishear. Use it as practice, not as a teacher.'),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final RecitationResult result;

  const _ResultCard({required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final missed = result.words.where((w) => w.status == WordStatus.missed).length;
    final wrong = result.words.where((w) => w.status == WordStatus.wrong).length;
    return PremiumCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${(result.score * 100).round()}%',
              style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary)),
          const SizedBox(height: 4),
          Text('${context.tr('Correct')}: ${result.correct}   ${context.tr('Close')}: ${result.close}   '
              '${context.tr('Wrong')}: $wrong   ${context.tr('Missed')}: $missed   ${context.tr('Extra')}: ${result.extraWords}'),
          const SizedBox(height: 4),
          Text(context.tr('Green is correct, orange is close, red is wrong or missed.'), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
