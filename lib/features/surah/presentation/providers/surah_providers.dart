import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/di/core_providers.dart';
import '../../data/datasources/surah_local_datasource.dart';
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

/// Reactive stream of favorite Surah numbers, sourced directly from the Hive
/// box so other features (e.g. Home's "Popular Surahs") can react instantly
/// to favorite toggles without depending on [surahListNotifierProvider].
final favoriteSurahNumbersProvider = StreamProvider<List<int>>((ref) {
  final box = ref.watch(favoriteSurahsBoxProvider);
  final controller = StreamController<List<int>>();

  void emit() {
    final raw = box.get(SurahLocalDataSourceImpl.favoritesKey) as List<dynamic>?;
    controller.add(raw?.cast<int>() ?? const []);
  }

  emit();
  final listenable = box.listenable();
  listenable.addListener(emit);
  ref.onDispose(() {
    listenable.removeListener(emit);
    controller.close();
  });

  return controller.stream;
});

/// Search query typed into the Surah list search bar.
final surahSearchQueryProvider = StateProvider<String>((ref) => '');

/// Revelation-place filter chip selected above the Surah list.
enum SurahRevelationFilter { all, makki, madani }

final surahRevelationFilterProvider = StateProvider<SurahRevelationFilter>((ref) => SurahRevelationFilter.all);

/// Derived, filtered list combining [surahListNotifierProvider] with
/// [surahSearchQueryProvider] and [surahRevelationFilterProvider]. Matches
/// Surah name (Arabic/English), translation, or Surah number, and the
/// selected Makki/Madani chip (the API reports "Meccan"/"Medinan").
final filteredSurahListProvider = Provider<AsyncValue<List<Surah>>>((ref) {
  final query = ref.watch(surahSearchQueryProvider).trim().toLowerCase();
  final revelationFilter = ref.watch(surahRevelationFilterProvider);
  return ref.watch(surahListNotifierProvider).whenData((surahs) {
    return surahs.where((s) {
      final matchesQuery = query.isEmpty ||
          s.nameEnglish.toLowerCase().contains(query) ||
          s.nameTranslation.toLowerCase().contains(query) ||
          s.nameArabic.contains(query) ||
          s.number.toString() == query;
      final matchesRevelation = switch (revelationFilter) {
        SurahRevelationFilter.all => true,
        SurahRevelationFilter.makki => s.revelationType.toLowerCase().startsWith('mecc'),
        SurahRevelationFilter.madani => s.revelationType.toLowerCase().startsWith('medin'),
      };
      return matchesQuery && matchesRevelation;
    }).toList();
  });
});
