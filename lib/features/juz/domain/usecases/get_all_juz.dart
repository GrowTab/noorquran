import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/juz_summary.dart';
import '../repositories/juz_repository.dart';

class GetAllJuz {
  final JuzRepository repository;

  const GetAllJuz(this.repository);

  Future<Either<Failure, List<JuzSummary>>> call() => repository.getAllJuz();
}
