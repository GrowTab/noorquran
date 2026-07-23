import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/reader_di.dart';
import '../../domain/entities/surah_detail.dart';

/// Arabic font size for the Reader screen (points), seeded from the user's
/// saved Settings and adjustable per-session via the +/- controls in the
/// app bar (those don't re-persist — Settings' slider is the durable path).
final readerFontSizeProvider = StateProvider<double>((ref) => ref.watch(settingsNotifierProvider).arabicFontSize);

/// Active translation edition code, seeded from Settings.
final readerTranslationEditionProvider =
    StateProvider<String>((ref) => ref.watch(settingsNotifierProvider).translationEdition);

final surahDetailProvider = FutureProvider.family<SurahDetail, int>((ref, surahNumber) async {
  final translationEdition = ref.watch(readerTranslationEditionProvider);
  final result = await ref.watch(getSurahDetailProvider).call(
        surahNumber: surahNumber,
        translationEdition: translationEdition,
      );
  return result.fold((failure) => throw failure, (detail) => detail);
});
