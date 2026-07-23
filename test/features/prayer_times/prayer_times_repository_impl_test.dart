import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/error/exceptions.dart';
import 'package:noor_quran/core/error/failures.dart';
import 'package:noor_quran/core/network/network_info.dart';
import 'package:noor_quran/features/prayer_times/data/datasources/prayer_times_local_datasource.dart';
import 'package:noor_quran/features/prayer_times/data/datasources/prayer_times_remote_datasource.dart';
import 'package:noor_quran/features/prayer_times/data/models/prayer_settings_model.dart';
import 'package:noor_quran/features/prayer_times/data/models/prayer_timings_model.dart';
import 'package:noor_quran/features/prayer_times/data/repositories/prayer_times_repository_impl.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/calculation_method.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/hijri_date.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/location_mode.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/madhab.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/prayer_location.dart';
import 'package:noor_quran/features/prayer_times/domain/entities/prayer_settings.dart';

class MockRemoteDataSource extends Mock implements PrayerTimesRemoteDataSource {}

class MockLocalDataSource extends Mock implements PrayerTimesLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late PrayerTimesRepositoryImpl repository;
  late MockRemoteDataSource remoteDataSource;
  late MockLocalDataSource localDataSource;
  late MockNetworkInfo networkInfo;

  final tLocation = const PrayerLocation(mode: LocationMode.gps, latitude: 21.4, longitude: 39.8);
  const tSettings = PrayerSettings();
  final tDate = DateTime(2026, 1, 1);

  PrayerTimingsModel makeTimings(DateTime day) => PrayerTimingsModel(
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

  setUpAll(() {
    registerFallbackValue(tLocation);
    registerFallbackValue(tSettings);
    registerFallbackValue(
      PrayerTimingsModel(
        date: DateTime(2026, 1, 1),
        imsak: DateTime(2026, 1, 1),
        fajr: DateTime(2026, 1, 1),
        sunrise: DateTime(2026, 1, 1),
        dhuhr: DateTime(2026, 1, 1),
        asr: DateTime(2026, 1, 1),
        maghrib: DateTime(2026, 1, 1),
        isha: DateTime(2026, 1, 1),
        midnight: DateTime(2026, 1, 1),
        hijriDate: const HijriDate(day: 1, month: 1, monthNameEn: '', monthNameAr: '', year: 1447, weekdayEn: ''),
      ),
    );
  });

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    localDataSource = MockLocalDataSource();
    networkInfo = MockNetworkInfo();
    repository = PrayerTimesRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
      networkInfo: networkInfo,
    );
  });

  group('getTodayTimings', () {
    test('returns Right with remote data when online and fetch succeeds', () async {
      final tTimings = makeTimings(tDate);
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remoteDataSource.getTimings(location: any(named: 'location'), settings: any(named: 'settings'), date: any(named: 'date')))
          .thenAnswer((_) async => tTimings);
      when(() => localDataSource.cacheTimings(any(), any())).thenAnswer((_) async {});

      final result = await repository.getTodayTimings(location: tLocation, settings: tSettings, date: tDate);

      expect(result, Right(tTimings));
      verify(() => localDataSource.cacheTimings(any(), tTimings)).called(1);
    });

    test('falls back to cache when offline', () async {
      final tTimings = makeTimings(tDate);
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      when(() => localDataSource.getCachedTimings(any())).thenReturn(tTimings);

      final result = await repository.getTodayTimings(location: tLocation, settings: tSettings, date: tDate);

      expect(result, Right(tTimings));
    });

    test('returns NetworkFailure when offline and nothing cached', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      when(() => localDataSource.getCachedTimings(any())).thenReturn(null);

      final result = await repository.getTodayTimings(location: tLocation, settings: tSettings, date: tDate);

      expect(result.isLeft(), isTrue);
      result.fold((failure) => expect(failure, isA<NetworkFailure>()), (_) => fail('expected Left'));
    });

    test('returns ServerFailure when online but remote throws and nothing cached', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remoteDataSource.getTimings(location: any(named: 'location'), settings: any(named: 'settings'), date: any(named: 'date')))
          .thenThrow(const ServerException('boom'));
      when(() => localDataSource.getCachedTimings(any())).thenReturn(null);

      final result = await repository.getTodayTimings(location: tLocation, settings: tSettings, date: tDate);

      expect(result.isLeft(), isTrue);
      result.fold((failure) => expect(failure, isA<ServerFailure>()), (_) => fail('expected Left'));
    });
  });

  group('settings/location passthrough', () {
    test('getPrayerSettings delegates to local datasource', () {
      when(() => localDataSource.getSettings()).thenReturn(
        const PrayerSettingsModel(calculationMethod: CalculationMethod.mwl, madhab: Madhab.shafi, notifications: {}, tuneOffsetsMinutes: {}),
      );

      final result = repository.getPrayerSettings();

      expect(result.calculationMethod, CalculationMethod.mwl);
    });
  });
}
