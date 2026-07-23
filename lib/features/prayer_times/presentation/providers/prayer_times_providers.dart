import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/prayer_times_di.dart';
import '../../domain/entities/prayer_timings.dart';
import 'prayer_location_providers.dart';
import 'prayer_settings_providers.dart';

/// Today's timings for the active location/settings.
final todayTimingsProvider = FutureProvider<PrayerTimings>((ref) async {
  final location = await ref.watch(prayerLocationNotifierProvider.future);
  final settings = ref.watch(prayerSettingsNotifierProvider);
  final result = await ref.watch(getTodayTimingsProvider).call(location: location, settings: settings);
  return result.fold((failure) => throw failure, (timings) => timings);
});

/// Tomorrow's timings — only Fajr is actually needed, but fetching the full
/// day keeps the repository/cache contract simple and lets it double as a
/// pre-fetch for tomorrow's screen load.
final tomorrowTimingsProvider = FutureProvider<PrayerTimings>((ref) async {
  final location = await ref.watch(prayerLocationNotifierProvider.future);
  final settings = ref.watch(prayerSettingsNotifierProvider);
  final tomorrow = DateTime.now().add(const Duration(days: 1));
  final result = await ref.watch(getTodayTimingsProvider).call(location: location, settings: settings, date: tomorrow);
  return result.fold((failure) => throw failure, (timings) => timings);
});

final monthlyTimingsProvider = FutureProvider.family<List<PrayerTimings>, ({int year, int month})>((ref, args) async {
  final location = await ref.watch(prayerLocationNotifierProvider.future);
  final settings = ref.watch(prayerSettingsNotifierProvider);
  final result = await ref
      .watch(getMonthlyTimingsProvider)
      .call(location: location, settings: settings, year: args.year, month: args.month);
  return result.fold((failure) => throw failure, (timings) => timings);
});

/// Ticks every minute so the countdown/current-prayer UI stays live without
/// re-hitting the network. Overridden with an empty stream in widget tests
/// to avoid leaving a pending `Timer` after the widget tree is disposed.
final clockTickProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now());
});

/// Live "current prayer" / "next prayer" / "time remaining" for today,
/// recomputed every minute purely from the already-fetched [PrayerTimings].
final prayerCountdownProvider = Provider<AsyncValue<PrayerCountdown>>((ref) {
  ref.watch(clockTickProvider);
  final todayAsync = ref.watch(todayTimingsProvider);
  final tomorrowAsync = ref.watch(tomorrowTimingsProvider);

  return todayAsync.when(
    data: (today) => AsyncData(
      computePrayerCountdown(
        today: today,
        now: DateTime.now(),
        tomorrowFajr: tomorrowAsync.asData?.value.fajr,
      ),
    ),
    loading: () => const AsyncLoading(),
    error: (error, stack) => AsyncError(error, stack),
  );
});
