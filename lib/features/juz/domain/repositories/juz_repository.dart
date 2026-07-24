import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/juz_detail.dart';
import '../entities/juz_summary.dart';

abstract class JuzRepository {
  Future<Either<Failure, List<JuzSummary>>> getAllJuz();

  Future<Either<Failure, JuzDetail>> getJuzDetail({
    required int juzNumber,
    required String translationEdition,
  });
}
