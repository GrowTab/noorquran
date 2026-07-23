import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/prayer_times_repository.dart';
import '../domain/usecases/get_monthly_timings.dart';
import '../domain/usecases/get_prayer_location.dart';
import '../domain/usecases/get_prayer_settings.dart';
import '../domain/usecases/get_today_timings.dart';
import '../domain/usecases/save_prayer_location.dart';
import '../domain/usecases/save_prayer_settings.dart';
import 'datasources/prayer_times_local_datasource.dart';
import 'datasources/prayer_times_remote_datasource.dart';
import 'repositories/prayer_times_repository_impl.dart';

final prayerTimesLocalDataSourceProvider = Provider<PrayerTimesLocalDataSource>((ref) {
  return PrayerTimesLocalDataSourceImpl(
    timingsBox: ref.watch(prayerTimesCacheBoxProvider),
    monthlyBox: ref.watch(prayerMonthlyCacheBoxProvider),
    settingsBox: ref.watch(prayerSettingsBoxProvider),
    locationBox: ref.watch(prayerLocationBoxProvider),
  );
});

final prayerTimesRemoteDataSourceProvider = Provider<PrayerTimesRemoteDataSource>((ref) {
  return PrayerTimesRemoteDataSourceImpl(ref.watch(dioProvider));
});

final prayerTimesRepositoryProvider = Provider<PrayerTimesRepository>((ref) {
  return PrayerTimesRepositoryImpl(
    remoteDataSource: ref.watch(prayerTimesRemoteDataSourceProvider),
    localDataSource: ref.watch(prayerTimesLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final getTodayTimingsProvider = Provider((ref) => GetTodayTimings(ref.watch(prayerTimesRepositoryProvider)));
final getMonthlyTimingsProvider = Provider((ref) => GetMonthlyTimings(ref.watch(prayerTimesRepositoryProvider)));
final getPrayerSettingsProvider = Provider((ref) => GetPrayerSettings(ref.watch(prayerTimesRepositoryProvider)));
final savePrayerSettingsProvider = Provider((ref) => SavePrayerSettings(ref.watch(prayerTimesRepositoryProvider)));
final getPrayerLocationProvider = Provider((ref) => GetPrayerLocation(ref.watch(prayerTimesRepositoryProvider)));
final savePrayerLocationProvider = Provider((ref) => SavePrayerLocation(ref.watch(prayerTimesRepositoryProvider)));
