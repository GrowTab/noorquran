import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/hadith.dart';
import '../../domain/entities/hadith_book.dart';
import '../../domain/entities/hadith_chapter.dart';
import '../../domain/entities/hadith_collection.dart';
import '../../domain/repositories/hadith_repository.dart';
import '../datasources/hadith_local_datasource.dart';
import '../datasources/hadith_remote_datasource.dart';
import '../models/hadith_model.dart';

/// A hadith collection is a static, versioned dataset, so once fetched it
/// is served from the local cache indefinitely (no re-fetch needed) —
/// falling back to the network only on a cache miss, and to an explicit
/// error when neither is available.
class HadithRepositoryImpl implements HadithRepository {
  final HadithRemoteDataSource remoteDataSource;
  final HadithLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  const HadithRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  @override
  List<HadithCollection> getAvailableCollections() => kAvailableHadithCollections;

  Future<Either<Failure, List<HadithModel>>> _getOrFetchAll(String collectionId) async {
    final cached = localDataSource.getCachedHadiths(collectionId);
    if (cached != null && cached.isNotEmpty) return Right(cached);

    final collection = findHadithCollection(collectionId);
    if (collection == null) return const Left(ServerFailure('Unknown Hadith collection.'));

    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      final hadiths = await remoteDataSource.getAllHadiths(collection);
      await localDataSource.cacheHadiths(collectionId, hadiths);
      return Right(hadiths);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ParsingException {
      return const Left(ParsingFailure());
    }
  }

  @override
  Future<Either<Failure, List<HadithBook>>> getBooks(String collectionId) async {
    final result = await _getOrFetchAll(collectionId);
    return result.map((hadiths) => deriveBooks(collectionId, hadiths).cast<HadithBook>());
  }

  @override
  Future<Either<Failure, List<HadithChapter>>> getChapters(String collectionId, int bookNumber) async {
    final result = await _getOrFetchAll(collectionId);
    return result.map((hadiths) => deriveChapters(collectionId, bookNumber, hadiths).cast<HadithChapter>());
  }

  @override
  Future<Either<Failure, List<Hadith>>> getHadiths(String collectionId, {int? bookNumber}) async {
    final result = await _getOrFetchAll(collectionId);
    return result.map((hadiths) {
      final list = bookNumber == null ? hadiths : hadiths.where((h) => h.bookNumber == bookNumber).toList();
      return list.cast<Hadith>();
    });
  }

  @override
  Future<Either<Failure, Hadith>> getHadithById(String collectionId, int hadithNumber) async {
    final result = await _getOrFetchAll(collectionId);
    return result.flatMap((hadiths) {
      for (final h in hadiths) {
        if (h.hadithNumber == hadithNumber) return Right(h);
      }
      return const Left(ServerFailure('Hadith not found.'));
    });
  }

  @override
  Future<Either<Failure, List<Hadith>>> searchHadiths(String collectionId, String query) async {
    final result = await _getOrFetchAll(collectionId);
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return result.map((h) => h.cast<Hadith>());
    return result.map((hadiths) => hadiths
        .where((h) =>
            h.translationText.toLowerCase().contains(normalized) ||
            h.arabicText.contains(query.trim()) ||
            h.referenceNumber.toLowerCase().contains(normalized) ||
            h.bookName.toLowerCase().contains(normalized) ||
            h.chapterName.toLowerCase().contains(normalized))
        .cast<Hadith>()
        .toList());
  }

  @override
  Future<Either<Failure, void>> downloadCollection(
    String collectionId, {
    void Function(double progress)? onProgress,
  }) async {
    final collection = findHadithCollection(collectionId);
    if (collection == null) return const Left(ServerFailure('Unknown Hadith collection.'));
    if (!await networkInfo.isConnected) return const Left(NetworkFailure());
    try {
      onProgress?.call(0.1);
      final hadiths = await remoteDataSource.getAllHadiths(collection);
      onProgress?.call(0.8);
      await localDataSource.cacheHadiths(collectionId, hadiths);
      await localDataSource.markDownloaded(collectionId);
      onProgress?.call(1.0);
      return const Right(null);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ParsingException {
      return const Left(ParsingFailure());
    }
  }

  @override
  Future<void> deleteDownloadedCollection(String collectionId) => localDataSource.removeDownload(collectionId);

  @override
  bool isCollectionDownloaded(String collectionId) => localDataSource.isCollectionDownloaded(collectionId);

  @override
  List<String> getDownloadedCollectionIds() => localDataSource.getDownloadedCollectionIds();
}
