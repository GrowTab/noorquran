import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../surah/presentation/providers/surah_providers.dart';
import '../../data/home_di.dart';
import '../../domain/entities/daily_verse.dart';
import '../../domain/entities/last_read.dart';
import '../../domain/entities/surah_summary.dart';

/// Each provider exposes `AsyncValue<T>` so the UI can render loading
/// skeletons, error/retry states, and empty states declaratively without
/// manual `setState` bookkeeping.

final surahListProvider = FutureProvider<List<SurahSummary>>((ref) async {
  final result = await ref.watch(getSurahListProvider).call();
  return result.fold((failure) => throw failure, (surahs) => surahs);
});

/// Surahs shown in the "Popular Surahs" section. If the user has marked any
/// Surahs as favorites, those are shown (so favorites are easy to track from
/// Home); otherwise this falls back to a curated list of well-known
/// short/frequently-read Surahs.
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
  final result = await ref.watch(getDailyVerseProvider).call();
  return result.fold((failure) => throw failure, (verse) => verse);
});

/// Tracks the user's current reading position for the "Continue Reading"
/// card. Reads from the Reader screen call [updatePosition] as the user
/// moves through Surahs; [togglePause] lets the user freeze their position
/// so further reading doesn't silently overwrite it.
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
