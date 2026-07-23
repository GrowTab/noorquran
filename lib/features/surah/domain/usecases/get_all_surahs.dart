import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah.dart';
import '../repositories/surah_repository.dart';

/// Fetches all 114 Surahs, each annotated with the user's favorite status.
class GetAllSurahs {
  final SurahRepository repository;

  const GetAllSurahs(this.repository);

  Future<Either<Failure, List<Surah>>> call() => repository.getAllSurahs();
}
