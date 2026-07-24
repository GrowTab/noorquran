import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/hadith.dart';
import '../repositories/hadith_repository.dart';

class SearchHadiths {
  final HadithRepository repository;

  const SearchHadiths(this.repository);

  Future<Either<Failure, List<Hadith>>> call(String collectionId, String query) =>
      repository.searchHadiths(collectionId, query);
}
