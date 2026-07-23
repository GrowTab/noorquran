import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah_summary.dart';
import '../repositories/home_repository.dart';

/// Fetches the 114-surah list for the "Popular Surahs" section.
class GetSurahList {
  final HomeRepository repository;

  const GetSurahList(this.repository);

  Future<Either<Failure, List<SurahSummary>>> call() => repository.getSurahList();
}
