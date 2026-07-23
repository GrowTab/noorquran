import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/error/exceptions.dart';
import 'package:noor_quran/core/error/failures.dart';
import 'package:noor_quran/core/network/network_info.dart';
import 'package:noor_quran/features/reader/data/datasources/reader_remote_datasource.dart';
import 'package:noor_quran/features/reader/data/models/ayah_model.dart';
import 'package:noor_quran/features/reader/data/models/surah_detail_model.dart';
import 'package:noor_quran/features/reader/data/repositories/reader_repository_impl.dart';

class MockRemoteDataSource extends Mock implements ReaderRemoteDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late ReaderRepositoryImpl repository;
  late MockRemoteDataSource remoteDataSource;
  late MockNetworkInfo networkInfo;

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    networkInfo = MockNetworkInfo();
    repository = ReaderRepositoryImpl(remoteDataSource: remoteDataSource, networkInfo: networkInfo);
  });

  const tDetail = SurahDetailModel(
    number: 1,
    nameArabic: 'سورة الفاتحة',
    nameEnglish: 'Al-Faatiha',
    nameTranslation: 'The Opening',
    revelationType: 'Meccan',
    ayahs: [
      AyahModel(
        globalNumber: 1,
        numberInSurah: 1,
        arabicText: 'بِسْمِ اللَّهِ',
        translationText: 'In the name of Allah',
        page: 1,
        juz: 1,
      ),
    ],
  );

  test('returns SurahDetail on success', () async {
    when(() => remoteDataSource.getSurahDetail(surahNumber: 1, translationEdition: 'en.sahih'))
        .thenAnswer((_) async => tDetail);

    final result = await repository.getSurahDetail(surahNumber: 1, translationEdition: 'en.sahih');

    expect(result, const Right(tDetail));
  });

  test('returns NetworkFailure when server fails while offline', () async {
    when(() => remoteDataSource.getSurahDetail(surahNumber: 1, translationEdition: 'en.sahih'))
        .thenThrow(const ServerException());
    when(() => networkInfo.isConnected).thenAnswer((_) async => false);

    final result = await repository.getSurahDetail(surahNumber: 1, translationEdition: 'en.sahih');

    result.fold((failure) => expect(failure, isA<NetworkFailure>()), (_) => fail('expected Left'));
  });

  test('returns ServerFailure when server fails while online', () async {
    when(() => remoteDataSource.getSurahDetail(surahNumber: 1, translationEdition: 'en.sahih'))
        .thenThrow(const ServerException());
    when(() => networkInfo.isConnected).thenAnswer((_) async => true);

    final result = await repository.getSurahDetail(surahNumber: 1, translationEdition: 'en.sahih');

    result.fold((failure) => expect(failure, isA<ServerFailure>()), (_) => fail('expected Left'));
  });
}
