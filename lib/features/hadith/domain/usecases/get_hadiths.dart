import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/hadith.dart';
import '../repositories/hadith_repository.dart';

class GetHadiths {
  final HadithRepository repository;

  const GetHadiths(this.repository);

  Future<Either<Failure, List<Hadith>>> call(String collectionId, {int? bookNumber}) =>
      repository.getHadiths(collectionId, bookNumber: bookNumber);
}
