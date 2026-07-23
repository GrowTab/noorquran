import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../reader/presentation/providers/reader_providers.dart';
import '../../domain/entities/memorization_plan.dart';
import '../../domain/entities/memorized_ayah.dart';
import '../providers/hifz_providers.dart';

/// Recall practice for one Memorization Plan: Arabic/translation can be
/// hidden and revealed per-Ayah on tap, with Mark Memorized / Difficult /
/// Review actions.
class HifzPracticeScreen extends ConsumerStatefulWidget {
  final MemorizationPlan plan;

  const HifzPracticeScreen({super.key, required this.plan});

  @override
  ConsumerState<HifzPracticeScreen> createState() => _HifzPracticeScreenState();
}

class _HifzPracticeScreenState extends ConsumerState<HifzPracticeScreen> {
  bool _hideArabic = false;
  bool _hideTranslation = true;
  final Set<int> _revealed = {};

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(surahDetailProvider(widget.plan.surahNumber));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.plan.surahNameEnglish} : ${widget.plan.startAyah}-${widget.plan.endAyah}'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Wrap(
              spacing: 8,
              children: [
                FilterChip(
                  label: const Text('Hide Arabic'),
                  selected: _hideArabic,
                  onSelected: (v) => setState(() => _hideArabic = v),
                ),
                FilterChip(
                  label: const Text('Hide Translation'),
                  selected: _hideTranslation,
                  onSelected: (v) => setState(() => _hideTranslation = v),
                ),
              ],
            ),
          ),
          Expanded(
            child: detail.when(
              data: (d) {
                final ayahs = d.ayahs
                    .where((a) => a.numberInSurah >= widget.plan.startAyah && a.numberInSurah <= widget.plan.endAyah)
                    .toList();
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: ayahs.length,
                  itemBuilder: (context, index) {
                    final ayah = ayahs[index];
                    final isRevealed = _revealed.contains(ayah.globalNumber);
                    final isMemorized = ref.watch(isMemorizedProvider(ayah.globalNumber));
                    final memorized = ref
                        .watch(memorizedAyahsProvider)
                        .firstWhereOrNull((a) => a.globalAyahNumber == ayah.globalNumber);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => setState(() {
                          if (isRevealed) {
                            _revealed.remove(ayah.globalNumber);
                          } else {
                            _revealed.add(ayah.globalNumber);
                          }
                        }),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Ayah ${ayah.numberInSurah}',
                                    style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.outline),
                                  ),
                                  Row(
                                    children: [
                                      if (memorized?.isDueForReview ?? false)
                                        const Padding(
                                          padding: EdgeInsets.only(right: 4),
                                          child: Icon(Icons.notifications_active_outlined, size: 18, color: Colors.orange),
                                        ),
                                      IconButton(
                                        tooltip: 'Difficult',
                                        icon: Icon(
                                          memorized?.isDifficult ?? false ? Icons.flag : Icons.flag_outlined,
                                          color: (memorized?.isDifficult ?? false) ? theme.colorScheme.error : null,
                                        ),
                                        onPressed: isMemorized
                                            ? () => ref
                                                .read(memorizedAyahsProvider.notifier)
                                                .toggleDifficult(ayah.globalNumber)
                                            : null,
                                      ),
                                      IconButton(
                                        tooltip: isMemorized ? 'Memorized' : 'Mark Memorized',
                                        icon: Icon(
                                          isMemorized ? Icons.check_circle : Icons.check_circle_outline,
                                          color: isMemorized ? Colors.green : null,
                                        ),
                                        onPressed: () {
                                          final notifier = ref.read(memorizedAyahsProvider.notifier);
                                          if (isMemorized) {
                                            notifier.unmark(ayah.globalNumber);
                                          } else {
                                            notifier.markMemorized(
                                              MemorizedAyah(
                                                globalAyahNumber: ayah.globalNumber,
                                                surahNumber: widget.plan.surahNumber,
                                                surahNameEnglish: widget.plan.surahNameEnglish,
                                                ayahNumberInSurah: ayah.numberInSurah,
                                                memorizedAt: DateTime.now(),
                                                nextReviewAt: DateTime.now().add(const Duration(days: 1)),
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              if (_hideArabic && !isRevealed)
                                Text('Tap to reveal Arabic text', style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic))
                              else
                                Text(
                                  ayah.arabicText,
                                  textAlign: TextAlign.right,
                                  textDirection: TextDirection.rtl,
                                  style: AppTextStyles.arabicAyah(fontSize: 24),
                                ),
                              if (!_hideTranslation || isRevealed) ...[
                                const SizedBox(height: 8),
                                Text(ayah.translationText, style: theme.textTheme.bodyMedium),
                              ],
                              if (memorized?.isDueForReview ?? false) ...[
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    OutlinedButton(
                                      onPressed: () => ref
                                          .read(memorizedAyahsProvider.notifier)
                                          .recordReview(ayah.globalNumber, remembered: false),
                                      child: const Text('Forgot'),
                                    ),
                                    const SizedBox(width: 12),
                                    FilledButton(
                                      onPressed: () => ref
                                          .read(memorizedAyahsProvider.notifier)
                                          .recordReview(ayah.globalNumber, remembered: true),
                                      child: const Text('Remembered'),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => const Center(child: Text('Could not load this Surah.')),
            ),
          ),
        ],
      ),
    );
  }
}
