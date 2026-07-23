import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/hijri_date.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/location_mode.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/prayer_location.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/prayer_timings.dart';
import 'package:noor_quran/features/prayer_times/presentation/providers/prayer_location_providers.dart';
import 'package:noor_quran/features/prayer_times/presentation/providers/prayer_times_providers.dart';
import 'package:noor_quran/features/prayer_times/presentation/screens/prayer_times_screen.dart';

PrayerTimings _makeTimings(DateTime day) => PrayerTimings(
      date: day,
      imsak: day.add(const Duration(hours: 4, minutes: 50)),
      fajr: day.add(const Duration(hours: 5)),
      sunrise: day.add(const Duration(hours: 6, minutes: 30)),
      dhuhr: day.add(const Duration(hours: 12)),
      asr: day.add(const Duration(hours: 15, minutes: 30)),
      maghrib: day.add(const Duration(hours: 18, minutes: 45)),
      isha: day.add(const Duration(hours: 20)),
      midnight: day.add(const Duration(hours: 23, minutes: 59)),
      hijriDate: const HijriDate(day: 1, month: 1, monthNameEn: 'Muharram', monthNameAr: 'محرم', year: 1447, weekdayEn: 'Monday'),
    );

class _FakeLocationNotifier extends PrayerLocationNotifier {
  @override
  Future<PrayerLocation> build() async =>
      const PrayerLocation(mode: LocationMode.manual, latitude: 21.4225, longitude: 39.8262, city: 'Makkah');
}

void main() {
  Widget buildApp({required List<Override> overrides}) {
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (context, state) => const PrayerTimesScreen()),
    ]);
    return ProviderScope(overrides: overrides, child: MaterialApp.router(routerConfig: router));
  }

  testWidgets('shows next-prayer countdown and prayer list once data loads', (tester) async {
    final today = _makeTimings(DateTime(2026, 1, 1));

    await tester.pumpWidget(
      buildApp(overrides: [
        todayTimingsProvider.overrideWith((ref) async => today),
        tomorrowTimingsProvider.overrideWith((ref) async => today),
        prayerLocationNotifierProvider.overrideWith(_FakeLocationNotifier.new),
        clockTickProvider.overrideWith((ref) => const Stream.empty()),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Prayer Times'), findsOneWidget);
    expect(find.text('Fajr'), findsWidgets);
    expect(find.text('Dhuhr'), findsWidgets);
  });

  testWidgets('shows an error state with retry when timings fail to load', (tester) async {
    await tester.pumpWidget(
      buildApp(overrides: [
        todayTimingsProvider.overrideWith((ref) async => throw Exception('offline')),
        tomorrowTimingsProvider.overrideWith((ref) async => throw Exception('offline')),
        prayerLocationNotifierProvider.overrideWith(_FakeLocationNotifier.new),
        clockTickProvider.overrideWith((ref) => const Stream.empty()),
      ]),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsWidgets);
  });
}
