import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../surah/presentation/providers/surah_providers.dart';
import '../../data/home_di.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/entities/last_read.dart';
import '../../domain/entities/surah_summary.dart';

final surahListProvider = FutureProvider<List<SurahSummary>>((ref) async {
  final result = await ref.watch(getSurahListProvider).call();
  return result.fold((failure) => throw failure, (surahs) => surahs);
});

final popularSurahsProvider = Provider<AsyncValue<List<SurahSummary>>>((ref) {
  const curatedNumbers = [1, 36, 55, 67, 18, 112, 113, 114];
  final favoriteNumbers = ref.watch(favoriteSurahNumbersProvider).valueOrNull ?? const [];

  return ref.watch(surahListProvider).whenData((surahs) {
    final byNumber = {for (final s in surahs) s.number: s};
    final numbers = favoriteNumbers.isNotEmpty ? (favoriteNumbers.toList()..sort()) : curatedNumbers;
    return numbers.map((n) => byNumber[n]).whereType<SurahSummary>().toList();
  });
});

final dailyVerseProvider = FutureProvider<DailyVerse>((ref) async {
  final translationEdition = ref.watch(settingsNotifierProvider.select((s) => s.translationEdition));
  final result = await ref.watch(getDailyVerseProvider).call(translationEdition: translationEdition);
  return result.fold((failure) => throw failure, (verse) => verse);
});

class LastReadNotifier extends AsyncNotifier<LastRead?> {
  @override
  Future<LastRead?> build() async {
    final result = await ref.watch(getLastReadProvider).call();
    return result.fold((failure) => throw failure, (lastRead) => lastRead);
  }

  Future<void> updatePosition({
    required int surahNumber,
    required String surahNameArabic,
    required String surahNameEnglish,
    required int ayahNumber,
    required int page,
  }) async {
    final current = state.valueOrNull;
    if (current != null && current.isPaused) return;

    final updated = LastRead(
      surahNumber: surahNumber,
      surahNameArabic: surahNameArabic,
      surahNameEnglish: surahNameEnglish,
      ayahNumber: ayahNumber,
      page: page,
      updatedAt: DateTime.now(),
    );
    if (current == updated) return;

    state = AsyncData(updated);
    await ref.read(saveLastReadProvider).call(updated);
  }

  Future<void> togglePause() async {
    final current = state.valueOrNull;
    if (current == null) return;

    final updated = current.copyWith(isPaused: !current.isPaused);
    state = AsyncData(updated);
    await ref.read(saveLastReadProvider).call(updated);
  }
}

final lastReadNotifierProvider = AsyncNotifierProvider<LastReadNotifier, LastRead?>(LastReadNotifier.new);

final recentlyPlayedProvider = FutureProvider<List<SurahSummary>>((ref) async {
  final result = await ref.watch(getRecentlyPlayedProvider).call();
  return result.fold((failure) => throw failure, (surahs) => surahs);
});

/// Records [surah] as played and refreshes Home's "Recently Played" list.
/// `addRecentlyPlayedProvider` writes straight to Hive without going through
/// a watched Riverpod state, so `recentlyPlayedProvider` (a plain
/// `FutureProvider`) would never notice a new entry on its own.
Future<void> logRecentlyPlayed(Ref ref, SurahSummary surah) async {
  await ref.read(addRecentlyPlayedProvider).call(surah);
  ref.invalidate(recentlyPlayedProvider);
}
