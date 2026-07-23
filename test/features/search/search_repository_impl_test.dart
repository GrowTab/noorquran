import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/error/exceptions.dart';
import 'package:noor_quran/core/error/failures.dart';
import 'package:noor_quran/core/network/network_info.dart';
import 'package:noor_quran/features/search/data/datasources/search_remote_datasource.dart';
import 'package:noor_quran/features/search/data/models/search_result_model.dart';
import 'package:noor_quran/features/search/data/repositories/search_repository_impl.dart';

class MockRemoteDataSource extends Mock implements SearchRemoteDataSource {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

void main() {
  late SearchRepositoryImpl repository;
  late MockRemoteDataSource remoteDataSource;
  late MockNetworkInfo networkInfo;

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    networkInfo = MockNetworkInfo();
    repository = SearchRepositoryImpl(remoteDataSource: remoteDataSource, networkInfo: networkInfo);
  });

  const tResult = SearchResultModel(
    globalAyahNumber: 262,
    surahNumber: 2,
    surahNameEnglish: 'Al-Baqara',
    surahNameArabic: 'البقرة',
    ayahNumberInSurah: 216,
    matchedText: 'Fighting has been enjoined upon you',
  );

  group('search', () {
    test('returns matches from the remote datasource when online', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remoteDataSource.search(keyword: 'fighting', edition: 'en.sahih'))
          .thenAnswer((_) async => [tResult]);

      final result = await repository.search(keyword: 'fighting', edition: 'en.sahih');

      result.fold((_) => fail('expected Right'), (results) => expect(results, equals(const [tResult])));
    });

    test('returns NetworkFailure immediately when offline, without calling remote', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => false);

      final result = await repository.search(keyword: 'fighting', edition: 'en.sahih');

      result.fold((failure) => expect(failure, isA<NetworkFailure>()), (_) => fail('expected Left'));
      verifyNever(() => remoteDataSource.search(keyword: any(named: 'keyword'), edition: any(named: 'edition')));
    });

    test('returns ServerFailure when the remote datasource throws', () async {
      when(() => networkInfo.isConnected).thenAnswer((_) async => true);
      when(() => remoteDataSource.search(keyword: 'xyz', edition: 'en.sahih')).thenThrow(const ServerException());

      final result = await repository.search(keyword: 'xyz', edition: 'en.sahih');

      result.fold((failure) => expect(failure, isA<ServerFailure>()), (_) => fail('expected Left'));
    });
  });

  group('searchSurahsLocally', () {
    test('matches by partial English name, case-insensitively', () {
      final matches = repository.searchSurahsLocally('baqar');

      expect(matches.single.number, 2);
      expect(matches.single.nameEnglish, 'Al-Baqara');
    });

    test('matches by exact Surah number', () {
      final matches = repository.searchSurahsLocally('114');

      expect(matches.single.number, 114);
      expect(matches.single.nameEnglish, 'An-Naas');
    });

    test('returns an empty list for an empty query', () {
      expect(repository.searchSurahsLocally(''), isEmpty);
    });

    test('returns an empty list for a number with no matching Surah', () {
      expect(repository.searchSurahsLocally('999'), isEmpty);
    });
  });
}
