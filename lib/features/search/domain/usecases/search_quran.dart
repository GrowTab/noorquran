import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/search_result.dart';
import '../repositories/search_repository.dart';

class SearchQuran {
  final SearchRepository repository;

  const SearchQuran(this.repository);

  Future<Either<Failure, List<SearchResult>>> call({required String keyword, required String edition}) =>
      repository.search(keyword: keyword, edition: edition);
}
