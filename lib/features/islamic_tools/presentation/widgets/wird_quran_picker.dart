import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../reader/presentation/providers/reader_providers.dart';
import '../../../surah/domain/entities/surah.dart';
import '../../../surah/presentation/providers/surah_providers.dart';
import '../../../surah/presentation/widgets/surah_list_tile.dart';
import '../../../surah/presentation/widgets/surah_search_bar.dart';
import '../../domain/entities/custom_wird_item.dart';

/// Lets the user pick a whole Surah or a specific Ayah from the Quran to
/// recite while counting Tasbeeh. Returns the built [CustomWirdItem], or
/// null if the flow was cancelled.
Future<CustomWirdItem?> showWirdQuranPicker(BuildContext context, {required bool pickAyah}) {
  return Navigator.of(context).push<CustomWirdItem>(
    MaterialPageRoute(builder: (_) => _SurahPickerScreen(pickAyah: pickAyah)),
  );
}

class _SurahPickerScreen extends ConsumerStatefulWidget {
  final bool pickAyah;

  const _SurahPickerScreen({required this.pickAyah});

  @override
  ConsumerState<_SurahPickerScreen> createState() => _SurahPickerScreenState();
}

class _SurahPickerScreenState extends ConsumerState<_SurahPickerScreen> {
  String _query = '';
  bool _loading = false;

  List<Surah> _filter(List<Surah> surahs) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return surahs;
    return surahs
        .where((s) =>
            s.nameEnglish.toLowerCase().contains(q) ||
            s.nameTranslation.toLowerCase().contains(q) ||
            s.nameArabic.contains(q) ||
            s.number.toString() == q)
        .toList();
  }

  Future<void> _selectSurah(Surah surah) async {
    if (widget.pickAyah) {
      final item = await Navigator.of(context).push<CustomWirdItem>(
        MaterialPageRoute(builder: (_) => _AyahPickerScreen(surah: surah)),
      );
      if (item != null && mounted) Navigator.of(context).pop(item);
      return;
    }

    setState(() => _loading = true);
    try {
      final detail = await ref.read(surahDetailProvider(surah.number).future);
      if (detail.ayahs.isEmpty || !mounted) return;
      // The whole Surah, not just its first ayah (which is only the
      // Bismillah for most Surahs).
      Navigator.of(context).pop(CustomWirdItem(
        id: 'surah_${surah.number}',
        title: surah.nameEnglish,
        arabicText: detail.ayahs.map((a) => a.arabicText).join(' '),
        meaning: detail.ayahs.map((a) => a.translationText).join(' '),
        surahNumber: surah.number,
        defaultTarget: 1,
      ));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not load this Surah. Please try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final surahsAsync = ref.watch(surahListNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: Text(widget.pickAyah ? 'Select Surah for Ayah' : 'Select Surah')),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SurahSearchBar(onChanged: (value) => setState(() => _query = value)),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: surahsAsync.when(
                    data: (surahs) {
                      final filtered = _filter(surahs);
                      if (filtered.isEmpty) {
                        return const Center(child: Text('No Surah found.'));
                      }
                      return ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final surah = filtered[index];
                          return SurahListTile(
                            surah: surah,
                            onTap: () => _selectSurah(surah),
                            onToggleFavorite: () =>
                                ref.read(surahListNotifierProvider.notifier).toggleFavorite(surah.number),
                          );
                        },
                      );
                    },
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, stack) => Center(child: Text('Failed to load Surahs: $error')),
                  ),
                ),
              ],
            ),
          ),
          if (_loading) const ColoredBox(color: Colors.black26, child: Center(child: CircularProgressIndicator())),
        ],
      ),
    );
  }
}

class _AyahPickerScreen extends ConsumerWidget {
  final Surah surah;

  const _AyahPickerScreen({required this.surah});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(surahDetailProvider(surah.number));
    return Scaffold(
      appBar: AppBar(title: Text('${surah.nameEnglish} — Select Ayah')),
      body: detailAsync.when(
        data: (detail) => ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: detail.ayahs.length,
          itemBuilder: (context, index) {
            final ayah = detail.ayahs[index];
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).pop(CustomWirdItem(
                  id: 'ayah_${surah.number}_${ayah.numberInSurah}',
                  title: '${surah.nameEnglish} : ${ayah.numberInSurah}',
                  arabicText: ayah.arabicText,
                  meaning: ayah.translationText,
                  surahNumber: surah.number,
                  ayahNumber: ayah.numberInSurah,
                  defaultTarget: 1,
                )),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        ayah.arabicText,
                        textAlign: TextAlign.right,
                        style: AppTextStyles.arabicAyah(fontSize: 24),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(ayah.translationText, style: Theme.of(context).textTheme.bodyMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Ayah ${ayah.numberInSurah}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Failed to load Ayat: $error')),
      ),
    );
  }
}
