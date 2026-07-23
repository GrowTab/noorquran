import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/error/exceptions.dart';
import 'package:noor_quran/core/error/failures.dart';
import 'package:noor_quran/core/network/network_info.dart';
import 'package:noor_quran/features/juz/data/datasources/juz_local_datasource.dart';
import 'package:noor_quran/features/juz/data/datasources/juz_remote_datasource.dart';
import 'package:noor_quran/features/juz/data/models/juz_ayah_model.dart';
import 'package:noor_quran/features/juz/data/models/juz_detail_model.dart';
import 'package:noor_quran/features/juz/data/models/juz_summary_model.dart';
import 'package:noor_quran/features/juz/data/repositories/juz_repository_impl.dart';
import 'package:noor_quran/features/reader/data/models/ayah_model.dart';

class MockLocalDataSource extends Mock implements JuzLocalDataSource {}

class MockRemoteDataSource extends Mock implements JuzRemoteDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late JuzRepositoryImpl repository;
  late MockLocalDataSource localDataSource;
  late MockRemoteDataSource remoteDataSource;
  late MockNetworkInfo networkInfo;

  setUp(() {
    localDataSource = MockLocalDataSource();
    remoteDataSource = MockRemoteDataSource();
    networkInfo = MockNetworkInfo();
    repository = JuzRepositoryImpl(
      localDataSource: localDataSource,
      remoteDataSource: remoteDataSource,
      networkInfo: networkInfo,
    );
  });

  test('getAllJuz returns the local datasource result wrapped in Right', () async {
    const tJuzList = [
      JuzSummaryModel(number: 1, startSurahName: 'Al-Faatiha', startAyahNumber: 1, endSurahName: 'Al-Baqara', endAyahNumber: 141),
    ];
    when(() => localDataSource.getAllJuz()).thenReturn(tJuzList);

    final result = await repository.getAllJuz();

    expect(result, const Right(tJuzList));
  });

  group('getJuzDetail', () {
    const tDetail = JuzDetailModel(
      juzNumber: 1,
      ayahs: [
        JuzAyahModel(
          ayah: AyahModel(
            globalNumber: 1,
            numberInSurah: 1,
            arabicText: 'بِسْمِ اللَّهِ',
            translationText: 'In the name of Allah',
            page: 1,
            juz: 1,
          ),
          surahNumber: 1,
          surahNameEnglish: 'Al-Faatiha',
        ),
      ],
    );

    test('returns JuzDetail on success', () async {
      when(() => remoteDataSource.getJuzDetail(juzNumber: 1, translationEdition: 'en.sahih'))
          .thenAnswer((_) async => tDetail);

      final result = await repository.getJuzDetail(juzNumber: 1, translationEdition: 'en.sahih');

      expect(result, const Right(tDetail));
    });

    test('returns NetworkFailure when the server fails while offline', () async {
      when(() => remoteDataSource.getJuzDetail(juzNumber: 1, translationEdition: 'en.sahih'))
          .thenThrow(const ServerException());
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.getJuzDetail(juzNumber: 1, translationEdition: 'en.sahih');

      result.fold((failure) => expect(failure, isA<NetworkFailure>()), (_) => fail('expected Left'));
    });
  });
}
