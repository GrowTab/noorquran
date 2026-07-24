import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/hadith.dart';
import '../repositories/hadith_repository.dart';

class GetHadithById {
  final HadithRepository repository;

  const GetHadithById(this.repository);

  Future<Either<Failure, Hadith>> call(String collectionId, int hadithNumber) =>
      repository.getHadithById(collectionId, hadithNumber);
}
