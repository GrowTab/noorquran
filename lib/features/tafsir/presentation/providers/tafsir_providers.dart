import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/tafsir_di.dart';
import '../../domain/entities/surah_introduction.dart';
import '../../domain/entities/tafsir_content.dart';
import '../../domain/entities/tafsir_source.dart';
import '../../domain/entities/word_translation.dart';

/// All authentic Tafsir sources the Quran.com API currently exposes.
final tafsirSourcesProvider = FutureProvider<List<TafsirSource>>((ref) async {
  final result = await ref.watch(getAvailableTafsirSourcesProvider).call();
  return result.fold((failure) => throw failure, (sources) => sources);
});

/// The user's chosen Tafsir source, persisted across sessions. Seeded from
/// Hive on first read; defaults to the first available source until a
/// choice is made.
class PreferredTafsirSourceNotifier extends Notifier<int?> {
  @override
  int? build() => ref.watch(tafsirRepositoryProvider).getPreferredTafsirSourceId();

  Future<void> select(int resourceId) async {
    state = resourceId;
    await ref.read(setPreferredTafsirSourceProvider).call(resourceId);
  }
}

final preferredTafsirSourceProvider = NotifierProvider<PreferredTafsirSourceNotifier, int?>(
  PreferredTafsirSourceNotifier.new,
);

/// Tafsir text for one Ayah from one source. Keyed as `resourceId:verseKey`.
final tafsirContentProvider = FutureProvider.family<TafsirContent, ({int resourceId, String verseKey})>(
  (ref, args) async {
    final result = await ref.watch(getTafsirProvider).call(resourceId: args.resourceId, verseKey: args.verseKey);
    return result.fold((failure) => throw failure, (content) => content);
  },
);

final surahIntroductionProvider = FutureProvider.family<SurahIntroduction, int>((ref, surahNumber) async {
  final result = await ref.watch(getSurahIntroductionProvider).call(surahNumber);
  return result.fold((failure) => throw failure, (introduction) => introduction);
});

final wordByWordProvider = FutureProvider.family<List<WordTranslation>, String>((ref, verseKey) async {
  final result = await ref.watch(getWordByWordProvider).call(verseKey);
  return result.fold((failure) => throw failure, (words) => words);
});

/// Arabic font size for the Tafsir screen, seeded from Settings like the
/// Reader screen's own font control.
final tafsirFontSizeProvider = StateProvider<double>((ref) => ref.watch(settingsNotifierProvider).arabicFontSize);

/// "Reader Mode" dark toggle scoped to the Tafsir screen only, independent
/// of the app-wide theme so users can go dark for focused study without
/// changing their global preference.
final tafsirReaderModeProvider = StateProvider<bool>((ref) => false);
