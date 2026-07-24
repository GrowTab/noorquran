import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/hadith_chapter.dart';
import '../repositories/hadith_repository.dart';

class GetChapters {
  final HadithRepository repository;

  const GetChapters(this.repository);

  Future<Either<Failure, List<HadithChapter>>> call(String collectionId, int bookNumber) =>
      repository.getChapters(collectionId, bookNumber);
}
