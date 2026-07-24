import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/search_result.dart';
import '../entities/surah_quick_match.dart';

abstract class SearchRepository {
  Future<Either<Failure, List<SearchResult>>> search({
    required String keyword,
    required String edition,
  });

  List<SurahQuickMatch> searchSurahsLocally(String query);
}
