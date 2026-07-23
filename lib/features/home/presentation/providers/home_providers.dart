import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// Top N Surahs from the full list, used for the "Popular Surahs" section.
/// A curated popularity ranking would require a non-API data source, so this
/// deterministically surfaces well-known short/frequently-read Surahs.
final popularSurahsProvider = Provider<AsyncValue<List<SurahSummary>>>((ref) {
  const popularNumbers = [1, 36, 55, 67, 18, 112, 113, 114];
  return ref.watch(surahListProvider).whenData((surahs) {
    final byNumber = {for (final s in surahs) s.number: s};
    return popularNumbers.map((n) => byNumber[n]).whereType<SurahSummary>().toList();
  });
});

final dailyVerseProvider = FutureProvider<DailyVerse>((ref) async {
  final result = await ref.watch(getDailyVerseProvider).call();
  return result.fold((failure) => throw failure, (verse) => verse);
});

final lastReadProvider = FutureProvider<LastRead?>((ref) async {
  final result = await ref.watch(getLastReadProvider).call();
  return result.fold((failure) => throw failure, (lastRead) => lastRead);
});

final recentlyPlayedProvider = FutureProvider<List<SurahSummary>>((ref) async {
  final result = await ref.watch(getRecentlyPlayedProvider).call();
  return result.fold((failure) => throw failure, (surahs) => surahs);
});
