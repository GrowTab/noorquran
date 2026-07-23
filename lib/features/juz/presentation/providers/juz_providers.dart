import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/juz_di.dart';
import '../../domain/entities/juz_detail.dart';
import '../../domain/entities/juz_summary.dart';

final allJuzProvider = FutureProvider<List<JuzSummary>>((ref) async {
  final result = await ref.watch(getAllJuzProvider).call();
  return result.fold((failure) => throw failure, (juz) => juz);
});

/// Kept as its own StateProvider (rather than reusing the Reader feature's
/// provider of the same shape) so Juz and Surah reading stay independently
/// adjustable per-session — a deliberate small duplication over a premature
/// shared abstraction. Both seed their initial value from the same Settings
/// record, though, so they start in sync.
final juzReaderFontSizeProvider = StateProvider<double>((ref) => ref.watch(settingsNotifierProvider).arabicFontSize);
final juzTranslationEditionProvider =
    StateProvider<String>((ref) => ref.watch(settingsNotifierProvider).translationEdition);

final juzDetailProvider = FutureProvider.family<JuzDetail, int>((ref, juzNumber) async {
  final translationEdition = ref.watch(juzTranslationEditionProvider);
  final result = await ref.watch(getJuzDetailProvider).call(
        juzNumber: juzNumber,
        translationEdition: translationEdition,
      );
  return result.fold((failure) => throw failure, (detail) => detail);
});
