import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah_summary.dart';
import '../repositories/home_repository.dart';

class GetSurahList {
  final HomeRepository repository;

  const GetSurahList(this.repository);

  Future<Either<Failure, List<SurahSummary>>> call() => repository.getSurahList();
}
