import 'package:dio/dio.dart';

import '../../../../core/constants/hadith_api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../domain/entities/hadith_collection.dart';
import '../models/hadith_book_model.dart';
import '../models/hadith_chapter_model.dart';
import '../models/hadith_edition_model.dart';
import '../models/hadith_model.dart';

/// Fetches the Arabic + translation editions of a collection from the
/// `fawazahmed0/hadith-api` CDN and merges them by hadith number. All
/// upstream-JSON-shape assumptions live in [HadithEditionModel]; this class
/// only orchestrates the two requests and the merge.
abstract class HadithRemoteDataSource {
  Future<List<HadithModel>> getAllHadiths(HadithCollection collection);
}

class HadithRemoteDataSourceImpl implements HadithRemoteDataSource {
  final Dio dio;

  const HadithRemoteDataSourceImpl(this.dio);

  Future<HadithEditionModel> _fetchEdition(String slug) async {
    final response = await dio.get(HadithApiConstants.editionUrl(slug));
    final data = response.data;
    if (data is! Map<String, dynamic>) throw const ParsingException();
    return HadithEditionModel.fromJson(data);
  }

  @override
  Future<List<HadithModel>> getAllHadiths(HadithCollection collection) async {
    try {
      final results = await Future.wait([
        _fetchEdition(collection.arabicEditionSlug),
        _fetchEdition(collection.translationEditionSlug),
      ]);
      final arabic = results[0];
      final translation = results[1];

      final arabicByNumber = {for (final h in arabic.hadiths) h.hadithNumber: h};

      final hadiths = <HadithModel>[];
      for (final entry in translation.hadiths) {
        final bookNumber = translation.bookNumberFor(entry.hadithNumber);
        final bookName = translation.sections[bookNumber] ?? 'Book $bookNumber';
        final arabicEntry = arabicByNumber[entry.hadithNumber];
        hadiths.add(HadithModel(
          collectionId: collection.id,
          hadithNumber: entry.hadithNumber,
          bookNumber: bookNumber,
          bookName: bookName,
          // No distinct chapter level from this source; chapter mirrors book.
          chapterNumber: bookNumber,
          chapterName: bookName,
          arabicText: arabicEntry?.text ?? '',
          translationText: entry.text,
          referenceNumber: entry.referenceHadith != null
              ? '${collection.name} ${entry.referenceBook ?? bookNumber}:${entry.referenceHadith}'
              : '${collection.name} #${entry.hadithNumber}',
          grade: entry.grade ?? arabicEntry?.grade,
          narrator: entry.narrator ?? arabicEntry?.narrator,
        ));
      }
      if (hadiths.isEmpty) throw const ServerException('No hadiths returned for this collection.');
      return hadiths;
    } on DioException {
      throw ServerException('Failed to fetch ${collection.name} from the server.');
    } on TypeError {
      throw const ParsingException();
    }
  }
}

/// Derives [HadithBookModel]s and [HadithChapterModel]s from an already
/// fetched/cached hadith list, grouped by book number, so the remote
/// datasource never needs a second request per level.
List<HadithBookModel> deriveBooks(String collectionId, List<HadithModel> hadiths) {
  final byBook = <int, ({String name, int count})>{};
  for (final h in hadiths) {
    final existing = byBook[h.bookNumber];
    byBook[h.bookNumber] = (name: h.bookName, count: (existing?.count ?? 0) + 1);
  }
  final books = byBook.entries
      .map((e) => HadithBookModel(
            collectionId: collectionId,
            bookNumber: e.key,
            name: e.value.name,
            hadithCount: e.value.count,
          ))
      .toList()
    ..sort((a, b) => a.bookNumber.compareTo(b.bookNumber));
  return books;
}

List<HadithChapterModel> deriveChapters(String collectionId, int bookNumber, List<HadithModel> hadiths) {
  final inBook = hadiths.where((h) => h.bookNumber == bookNumber);
  final byChapter = <int, ({String name, int count})>{};
  for (final h in inBook) {
    final existing = byChapter[h.chapterNumber];
    byChapter[h.chapterNumber] = (name: h.chapterName, count: (existing?.count ?? 0) + 1);
  }
  final chapters = byChapter.entries
      .map((e) => HadithChapterModel(
            collectionId: collectionId,
            bookNumber: bookNumber,
            chapterNumber: e.key,
            name: e.value.name,
            hadithCount: e.value.count,
          ))
      .toList()
    ..sort((a, b) => a.chapterNumber.compareTo(b.chapterNumber));
  return chapters;
}
