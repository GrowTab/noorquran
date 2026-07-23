import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/search_result.dart';
import '../entities/surah_quick_match.dart';

/// Search has no meaningful offline behavior for full-text Ayah matches
/// (there's no local full-text index of the Quran), so [search] always hits
/// AlQuran Cloud's `GET /search/{keyword}/all/{edition}` endpoint.
/// [searchSurahsLocally] is pure and offline, computed from static metadata.
abstract class SearchRepository {
  Future<Either<Failure, List<SearchResult>>> search({
    required String keyword,
    required String edition,
  });

  List<SurahQuickMatch> searchSurahsLocally(String query);
}
