import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/error/exceptions.dart';
import 'package:noor_quran/core/error/failures.dart';
import 'package:noor_quran/core/network/network_info.dart';
import 'package:noor_quran/features/home/data/datasources/home_local_datasource.dart';
import 'package:noor_quran/features/home/data/datasources/home_remote_datasource.dart';
import 'package:noor_quran/features/home/data/models/surah_summary_model.dart';
import 'package:noor_quran/features/home/data/repositories/home_repository_impl.dart';
import 'package:noor_quran/features/home/domain/entities/last_read.dart';

class MockRemoteDataSource extends Mock implements HomeRemoteDataSource {}

class MockLocalDataSource extends Mock implements HomeLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late HomeRepositoryImpl repository;
  late MockRemoteDataSource remoteDataSource;
  late MockLocalDataSource localDataSource;
  late MockNetworkInfo networkInfo;

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    localDataSource = MockLocalDataSource();
    networkInfo = MockNetworkInfo();
    repository = HomeRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
      networkInfo: networkInfo,
    );
  });

  const tSurah = SurahSummaryModel(
    number: 1,
    nameArabic: 'سورة الفاتحة',
    nameEnglish: 'Al-Faatiha',
    nameTranslation: 'The Opening',
    revelationType: 'Meccan',
    numberOfAyahs: 7,
  );

  group('getSurahList', () {
    test('returns remote data and caches it when online', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remoteDataSource.getSurahList()).thenAnswer((_) async => [tSurah]);
      when(() => localDataSource.cacheSurahList(any())).thenAnswer((_) async {});

      final result = await repository.getSurahList();

      result.fold((_) => fail('expected Right'), (surahs) => expect(surahs, equals(const [tSurah])));
      verify(() => localDataSource.cacheSurahList([tSurah])).called(1);
    });

    test('falls back to cache when offline', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      when(() => localDataSource.getCachedSurahList()).thenReturn([tSurah]);

      final result = await repository.getSurahList();

      result.fold((_) => fail('expected Right'), (surahs) => expect(surahs, equals(const [tSurah])));
      verifyNever(() => remoteDataSource.getSurahList());
    });

    test('returns NetworkFailure when offline and cache is empty', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      when(() => localDataSource.getCachedSurahList()).thenThrow(const CacheException());

      final result = await repository.getSurahList();

      expect(result, isA<Left>());
      result.fold((failure) => expect(failure, isA<NetworkFailure>()), (_) => fail('expected Left'));
    });

    test('falls back to cache when remote throws ServerException', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remoteDataSource.getSurahList()).thenThrow(const ServerException());
      when(() => localDataSource.getCachedSurahList()).thenReturn([tSurah]);

      final result = await repository.getSurahList();

      result.fold((_) => fail('expected Right'), (surahs) => expect(surahs, equals(const [tSurah])));
    });
  });

  group('saveLastRead / getLastRead', () {
    final tLastRead = LastRead(
      surahNumber: 1,
      surahNameArabic: 'الفاتحة',
      surahNameEnglish: 'Al-Faatiha',
      ayahNumber: 3,
      page: 1,
      updatedAt: DateTime(2026, 1, 1),
    );

    test('saveLastRead delegates to local data source', () async {
      when(() => localDataSource.saveLastRead(tLastRead)).thenAnswer((_) async {});

      final result = await repository.saveLastRead(tLastRead);

      expect(result, const Right(unit));
      verify(() => localDataSource.saveLastRead(tLastRead)).called(1);
    });

    test('getLastRead returns null when nothing saved', () async {
      when(() => localDataSource.getLastRead()).thenReturn(null);

      final result = await repository.getLastRead();

      expect(result, const Right(null));
    });
  });
}
