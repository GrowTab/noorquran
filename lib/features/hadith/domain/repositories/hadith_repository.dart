import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/hadith.dart';
import '../entities/hadith_book.dart';
import '../entities/hadith_chapter.dart';
import '../entities/hadith_collection.dart';

/// Contract for all Hadith data. Every method returns only authentic
/// content fetched from the `fawazahmed0/hadith-api` CDN (or the local
/// offline cache of a previous fetch/download) — never AI-generated text.
abstract class HadithRepository {
  List<HadithCollection> getAvailableCollections();

  Future<Either<Failure, List<HadithBook>>> getBooks(String collectionId);

  Future<Either<Failure, List<HadithChapter>>> getChapters(String collectionId, int bookNumber);

  Future<Either<Failure, List<Hadith>>> getHadiths(String collectionId, {int? bookNumber});

  Future<Either<Failure, Hadith>> getHadithById(String collectionId, int hadithNumber);

  Future<Either<Failure, List<Hadith>>> searchHadiths(String collectionId, String query);

  /// Downloads and caches every hadith of [collectionId] for offline use.
  /// [onProgress] receives a 0.0–1.0 fraction as pages/editions complete.
  Future<Either<Failure, void>> downloadCollection(String collectionId, {void Function(double progress)? onProgress});

  Future<void> deleteDownloadedCollection(String collectionId);

  bool isCollectionDownloaded(String collectionId);

  List<String> getDownloadedCollectionIds();
}
