import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/hadith.dart';
import '../entities/hadith_book.dart';
import '../entities/hadith_chapter.dart';
import '../entities/hadith_collection.dart';

abstract class HadithRepository {
  List<HadithCollection> getAvailableCollections();

  Future<Either<Failure, List<HadithBook>>> getBooks(String collectionId);

  Future<Either<Failure, List<HadithChapter>>> getChapters(String collectionId, int bookNumber);

  Future<Either<Failure, List<Hadith>>> getHadiths(String collectionId, {int? bookNumber});

  Future<Either<Failure, Hadith>> getHadithById(String collectionId, int hadithNumber);

  Future<Either<Failure, List<Hadith>>> searchHadiths(String collectionId, String query);

  Future<Either<Failure, void>> downloadCollection(String collectionId, {void Function(double progress)? onProgress});

  Future<void> deleteDownloadedCollection(String collectionId);

  bool isCollectionDownloaded(String collectionId);

  List<String> getDownloadedCollectionIds();
}
