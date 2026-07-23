import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/error/exceptions.dart';
import 'package:noor_quran/features/downloads/data/datasources/downloads_local_datasource.dart';
import 'package:noor_quran/features/downloads/data/datasources/downloads_remote_datasource.dart';
import 'package:noor_quran/features/downloads/data/repositories/downloads_repository_impl.dart';
import 'package:noor_quran/features/downloads/domain/entities/download_status.dart';

class MockRemoteDataSource extends Mock implements DownloadsRemoteDataSource {}

class MockLocalDataSource extends Mock implements DownloadsLocalDataSource {}

class MockCacheStore extends Mock implements CacheStore {}

void main() {
  late DownloadsRepositoryImpl repository;
  late MockRemoteDataSource remoteDataSource;
  late MockLocalDataSource localDataSource;
  late MockCacheStore cacheStore;

  setUpAll(() {
    registerFallbackValue(const DownloadStatus());
  });

  setUp(() {
    remoteDataSource = MockRemoteDataSource();
    localDataSource = MockLocalDataSource();
    cacheStore = MockCacheStore();
    repository = DownloadsRepositoryImpl(
      remoteDataSource: remoteDataSource,
      localDataSource: localDataSource,
      cacheStore: cacheStore,
    );

    when(() => localDataSource.saveStatus(any())).thenAnswer((_) async {});
  });

  test('downloadEntireQuran marks the status complete on success', () async {
    when(() => remoteDataSource.fetchAllSurahs(
          translationEdition: any(named: 'translationEdition'),
          onProgress: any(named: 'onProgress'),
        )).thenAnswer((invocation) async {
      final onProgress =
          invocation.namedArguments[#onProgress] as void Function(int completed, int total);
      onProgress(114, 114);
    });

    final result = await repository.downloadEntireQuran(
      translationEdition: 'en.sahih',
      onProgress: (completed, total) {},
    );

    expect(result.isRight(), isTrue);
    verify(() => localDataSource.saveStatus(any(
          that: isA<DownloadStatus>().having((s) => s.isComplete, 'isComplete', isTrue),
        ))).called(1);
  });

  test('downloadEntireQuran returns a ServerFailure when the remote datasource throws', () async {
    when(() => remoteDataSource.fetchAllSurahs(
          translationEdition: any(named: 'translationEdition'),
          onProgress: any(named: 'onProgress'),
        )).thenThrow(const ServerException());
    when(() => localDataSource.getStatus()).thenReturn(const DownloadStatus());

    final result = await repository.downloadEntireQuran(
      translationEdition: 'en.sahih',
      onProgress: (completed, total) {},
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
