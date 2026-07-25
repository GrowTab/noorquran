import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/error/exceptions.dart';
import 'package:noor_quran/core/network/network_info.dart';
import 'package:noor_quran/features/downloads/data/datasources/downloads_local_datasource.dart';
import 'package:noor_quran/features/downloads/data/datasources/downloads_remote_datasource.dart';
import 'package:noor_quran/features/downloads/data/repositories/downloads_repository_impl.dart';
import 'package:noor_quran/features/downloads/domain/entities/download_status.dart';

class MockRemoteDataSource extends Mock implements DownloadsRemoteDataSource {}

class MockLocalDataSource extends Mock implements DownloadsLocalDataSource {}

class MockCacheStore extends Mock implements CacheStore {}

class MockNetworkInfo extends Mock implements NetworkInfo {}

class _NetworkInfoFake extends Fake implements NetworkInfo {}

void main() {
  late DownloadsRepositoryImpl repository;
  late MockRemoteDataSource remoteDataSource;
  late MockLocalDataSource localDataSource;
  late MockCacheStore cacheStore;
  late MockNetworkInfo networkInfo;

  setUpAll(() {
    registerFallbackValue(const DownloadStatus());
    registerFallbackValue(_NetworkInfoFake());
    registerFallbackValue(({
      required int completed,
      required int total,
      required int downloadedBytes,
      required int totalBytes,
      required String currentSurahName,
    }) {} as DownloadProgressCallback);
    registerFallbackValue((bool _) {});
  });

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    localDataSource = MockLocalDataSource();
    cacheStore = MockCacheStore();
    networkInfo = MockNetworkInfo();
    repository = DownloadsRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
      cacheStore: cacheStore,
      networkInfo: networkInfo,
    );

    when(() => localDataSource.saveStatus(any())).thenAnswer((_) async {});
    when(() => localDataSource.getStatus()).thenReturn(const DownloadStatus());
  });

  test('downloadEntireQuran marks the status complete on success', () async {
    when(() => remoteDataSource.fetchAllSurahs(
          translationEdition: any(named: 'translationEdition'),
          resumeFromSurah: any(named: 'resumeFromSurah'),
          initialDownloadedBytes: any(named: 'initialDownloadedBytes'),
          networkInfo: any(named: 'networkInfo'),
          onProgress: any(named: 'onProgress'),
          onWaitingForNetwork: any(named: 'onWaitingForNetwork'),
        )).thenAnswer((invocation) async {
      final onProgress = invocation.namedArguments[#onProgress] as DownloadProgressCallback;
      onProgress(completed: 114, total: 114, downloadedBytes: 5000, totalBytes: 5000, currentSurahName: 'An-Naas');
    });

    final result = await repository.downloadEntireQuran(
      translationEdition: 'en.sahih',
      onProgress: ({
        required completed,
        required total,
        required downloadedBytes,
        required totalBytes,
        required currentSurahName,
      }) {},
      onWaitingForNetwork: (_) {},
    );

    expect(result.isRight(), isTrue);
    verify(() => localDataSource.saveStatus(any(
          that: isA<DownloadStatus>().having((s) => s.isComplete, 'isComplete', isTrue),
        ))).called(1);
  });

  test('downloadEntireQuran skips the network call when already complete', () async {
    when(() => localDataSource.getStatus()).thenReturn(
      const DownloadStatus(isComplete: true, completedSurahs: 114, totalSurahs: 114, downloadedTranslationEdition: 'en.sahih'),
    );

    final result = await repository.downloadEntireQuran(
      translationEdition: 'en.sahih',
      onProgress: ({
        required completed,
        required total,
        required downloadedBytes,
        required totalBytes,
        required currentSurahName,
      }) {},
      onWaitingForNetwork: (_) {},
    );

    expect(result.isRight(), isTrue);
    verifyNever(() => remoteDataSource.fetchAllSurahs(
          translationEdition: any(named: 'translationEdition'),
          resumeFromSurah: any(named: 'resumeFromSurah'),
          initialDownloadedBytes: any(named: 'initialDownloadedBytes'),
          networkInfo: any(named: 'networkInfo'),
          onProgress: any(named: 'onProgress'),
          onWaitingForNetwork: any(named: 'onWaitingForNetwork'),
        ));
  });

  test('downloadEntireQuran resumes from the last completed surah', () async {
    when(() => localDataSource.getStatus()).thenReturn(
      const DownloadStatus(completedSurahs: 40, totalSurahs: 114, downloadedBytes: 1000),
    );
    when(() => remoteDataSource.fetchAllSurahs(
          translationEdition: any(named: 'translationEdition'),
          resumeFromSurah: any(named: 'resumeFromSurah'),
          initialDownloadedBytes: any(named: 'initialDownloadedBytes'),
          networkInfo: any(named: 'networkInfo'),
          onProgress: any(named: 'onProgress'),
          onWaitingForNetwork: any(named: 'onWaitingForNetwork'),
        )).thenAnswer((invocation) async {
      final onProgress = invocation.namedArguments[#onProgress] as DownloadProgressCallback;
      onProgress(completed: 114, total: 114, downloadedBytes: 5000, totalBytes: 5000, currentSurahName: 'An-Naas');
    });

    await repository.downloadEntireQuran(
      translationEdition: 'en.sahih',
      onProgress: ({
        required completed,
        required total,
        required downloadedBytes,
        required totalBytes,
        required currentSurahName,
      }) {},
      onWaitingForNetwork: (_) {},
    );

    verify(() => remoteDataSource.fetchAllSurahs(
          translationEdition: any(named: 'translationEdition', that: equals('en.sahih')),
          resumeFromSurah: any(named: 'resumeFromSurah', that: equals(41)),
          initialDownloadedBytes: any(named: 'initialDownloadedBytes', that: equals(1000)),
          networkInfo: any(named: 'networkInfo'),
          onProgress: any(named: 'onProgress'),
          onWaitingForNetwork: any(named: 'onWaitingForNetwork'),
        )).called(1);
  });

  test('downloadEntireQuran returns a ServerFailure when the remote datasource throws', () async {
    when(() => remoteDataSource.fetchAllSurahs(
          translationEdition: any(named: 'translationEdition'),
          resumeFromSurah: any(named: 'resumeFromSurah'),
          initialDownloadedBytes: any(named: 'initialDownloadedBytes'),
          networkInfo: any(named: 'networkInfo'),
          onProgress: any(named: 'onProgress'),
          onWaitingForNetwork: any(named: 'onWaitingForNetwork'),
        )).thenThrow(const ServerException());

    final result = await repository.downloadEntireQuran(
      translationEdition: 'en.sahih',
      onProgress: ({
        required completed,
        required total,
        required downloadedBytes,
        required totalBytes,
        required currentSurahName,
      }) {},
      onWaitingForNetwork: (_) {},
    );

    expect(result.isLeft(), isTrue);
  });

  test('clearCache delegates to the CacheStore', () async {
    when(() => cacheStore.clean()).thenAnswer((_) async {});

    await repository.clearCache();

    verify(() => cacheStore.clean()).called(1);
  });

  test('clearDownloadStatus delegates to the local datasource', () async {
    when(() => localDataSource.clearStatus()).thenAnswer((_) async {});

    await repository.clearDownloadStatus();

    verify(() => localDataSource.clearStatus()).called(1);
  });
}
