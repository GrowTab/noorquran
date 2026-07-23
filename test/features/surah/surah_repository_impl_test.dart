import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/error/exceptions.dart';
import 'package:noor_quran/core/error/failures.dart';
import 'package:noor_quran/core/network/network_info.dart';
import 'package:noor_quran/features/surah/data/datasources/surah_local_datasource.dart';
import 'package:noor_quran/features/surah/data/datasources/surah_remote_datasource.dart';
import 'package:noor_quran/features/surah/data/models/surah_model.dart';
import 'package:noor_quran/features/surah/data/repositories/surah_repository_impl.dart';

class MockRemoteDataSource extends Mock implements SurahRemoteDataSource {}

class MockLocalDataSource extends Mock implements SurahLocalDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late SurahRepositoryImpl repository;
  late MockRemoteDataSource remoteDataSource;
  late MockLocalDataSource localDataSource;
  late MockNetworkInfo networkInfo;

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    localDataSource = MockLocalDataSource();
    networkInfo = MockNetworkInfo();
    repository = SurahRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
      networkInfo: networkInfo,
    );
  });

  const tSurah = SurahModel(
    number: 1,
    nameArabic: 'سورة الفاتحة',
    nameEnglish: 'Al-Faatiha',
    nameTranslation: 'The Opening',
    revelationType: 'Meccan',
    numberOfAyahs: 7,
  );

  group('getAllSurahs', () {
    test('marks Surahs as favorite based on local favorites list', () async {
      when(() => localDataSource.getFavoriteSurahNumbers()).thenReturn([1]);
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remoteDataSource.getAllSurahs()).thenAnswer((_) async => [tSurah]);
      when(() => localDataSource.cacheSurahs(any())).thenAnswer((_) async {});

      final result = await repository.getAllSurahs();

      result.fold(
        (_) => fail('expected Right'),
        (surahs) {
          expect(surahs.single.number, 1);
          expect(surahs.single.isFavorite, isTrue);
        },
      );
    });

    test('falls back to cache when offline', () async {
      when(() => localDataSource.getFavoriteSurahNumbers()).thenReturn([]);
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      when(() => localDataSource.getCachedSurahs()).thenReturn([tSurah]);

      final result = await repository.getAllSurahs();

      result.fold((_) => fail('expected Right'), (surahs) => expect(surahs.single.isFavorite, isFalse));
      verifyNever(() => remoteDataSource.getAllSurahs());
    });

    test('returns NetworkFailure when offline and cache is empty', () async {
      when(() => localDataSource.getFavoriteSurahNumbers()).thenReturn([]);
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);
      when(() => localDataSource.getCachedSurahs()).thenThrow(const CacheException());

      final result = await repository.getAllSurahs();

      expect(result, isA<Left>());
      result.fold((failure) => expect(failure, isA<NetworkFailure>()), (_) => fail('expected Left'));
    });
  });

  group('toggleFavorite', () {
    test('delegates to local data source and returns Right(unit)', () async {
      when(() => localDataSource.toggleFavorite(1)).thenAnswer((_) async {});

      final result = await repository.toggleFavorite(1);

      expect(result, const Right(unit));
      verify(() => localDataSource.toggleFavorite(1)).called(1);
    });
  });
}
