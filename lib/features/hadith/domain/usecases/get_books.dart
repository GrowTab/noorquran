import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/hadith_book.dart';
import '../repositories/hadith_repository.dart';

class GetBooks {
  final HadithRepository repository;

  const GetBooks(this.repository);

  Future<Either<Failure, List<HadithBook>>> call(String collectionId) => repository.getBooks(collectionId);
}
