import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/surah_di.dart';
import '../../domain/entities/surah.dart';

/// Holds the 114-surah list and lets the UI toggle favorites optimistically
/// without refetching. An [AsyncNotifier] (rather than a plain
/// FutureProvider) is used because favorite toggling needs to mutate the
/// already-loaded list in place.
class SurahListNotifier extends AsyncNotifier<List<Surah>> {
  @override
  Future<List<Surah>> build() async {
    final result = await ref.watch(getAllSurahsProvider).call();
    return result.fold((failure) => throw failure, (surahs) => surahs);
  }

  Future<void> toggleFavorite(int surahNumber) async {
    final current = state.valueOrNull;
    if (current == null) return;

    // Optimistic update so the UI reacts instantly.
    state = AsyncData([
      for (final surah in current)
        if (surah.number == surahNumber) surah.copyWith(isFavorite: !surah.isFavorite) else surah,
    ]);

    final result = await ref.read(toggleFavoriteSurahProvider).call(surahNumber);
    result.fold((failure) {
      // Revert on failure.
      state = AsyncData(current);
    }, (_) {});
  }
}

final surahListNotifierProvider = AsyncNotifierProvider<SurahListNotifier, List<Surah>>(SurahListNotifier.new);

/// Search query typed into the Surah list search bar.
final surahSearchQueryProvider = StateProvider<String>((ref) => '');

/// Derived, filtered list combining [surahListNotifierProvider] with
/// [surahSearchQueryProvider]. Matches Surah name (Arabic/English),
/// translation, or Surah number.
final filteredSurahListProvider = Provider<AsyncValue<List<Surah>>>((ref) {
  final query = ref.watch(surahSearchQueryProvider).trim().toLowerCase();
  return ref.watch(surahListNotifierProvider).whenData((surahs) {
    if (query.isEmpty) return surahs;
    return surahs.where((s) {
      return s.nameEnglish.toLowerCase().contains(query) ||
          s.nameTranslation.toLowerCase().contains(query) ||
          s.nameArabic.contains(query) ||
          s.number.toString() == query;
    }).toList();
  });
});
