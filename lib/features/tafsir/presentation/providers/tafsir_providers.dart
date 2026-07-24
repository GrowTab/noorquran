import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/tafsir_di.dart';
import '../../domain/entities/surah_introduction.dart';
import '../../domain/entities/tafsir_content.dart';
import '../../domain/entities/tafsir_source.dart';
import '../../domain/entities/word_translation.dart';

final tafsirSourcesProvider = FutureProvider<List<TafsirSource>>((ref) async {
  final result = await ref.watch(getAvailableTafsirSourcesProvider).call();
  return result.fold((failure) => throw failure, (sources) => sources);
});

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

final tafsirFontSizeProvider = StateProvider<double>((ref) => ref.watch(settingsNotifierProvider).arabicFontSize);

final tafsirReaderModeProvider = StateProvider<bool>((ref) => false);
