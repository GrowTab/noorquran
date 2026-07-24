import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/reader_di.dart';
import '../../domain/entities/surah_detail.dart';

final readerFontSizeProvider = StateProvider<double>((ref) => ref.watch(settingsNotifierProvider).arabicFontSize);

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
