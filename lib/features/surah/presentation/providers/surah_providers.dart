import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/di/core_providers.dart';
import '../../data/datasources/surah_local_datasource.dart';
import '../../data/surah_di.dart';
import '../../domain/entities/surah.dart';

class SurahListNotifier extends AsyncNotifier<List<Surah>> {
  @override
  Future<List<Surah>> build() async {
    final result = await ref.watch(getAllSurahsProvider).call();
    return result.fold((failure) => throw failure, (surahs) => surahs);
  }

  Future<void> toggleFavorite(int surahNumber) async {
    final current = state.valueOrNull;
    if (current == null) return;

    state = AsyncData([
      for (final surah in current)
        if (surah.number == surahNumber) surah.copyWith(isFavorite: !surah.isFavorite) else surah,
    ]);

    final result = await ref.read(toggleFavoriteSurahProvider).call(surahNumber);
    result.fold((failure) {

      state = AsyncData(current);
    }, (_) {});
  }
}

final surahListNotifierProvider = AsyncNotifierProvider<SurahListNotifier, List<Surah>>(SurahListNotifier.new);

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

final surahSearchQueryProvider = StateProvider<String>((ref) => '');

enum SurahRevelationFilter { all, makki, madani }

final surahRevelationFilterProvider = StateProvider<SurahRevelationFilter>((ref) => SurahRevelationFilter.all);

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
