import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/juz_detail.dart';
import '../entities/juz_summary.dart';

abstract class JuzRepository {
  /// All 30 Juz boundaries. Purely local/static — no network required.
  Future<Either<Failure, List<JuzSummary>>> getAllJuz();

  /// Full Ayah text (Arabic + translation) for one Juz, fetched from
  /// `GET /juz/{n}/{edition}` on AlQuran Cloud.
  Future<Either<Failure, JuzDetail>> getJuzDetail({
    required int juzNumber,
    required String translationEdition,
  });
}
