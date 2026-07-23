import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/juz_detail.dart';
import '../repositories/juz_repository.dart';

class GetJuzDetail {
  final JuzRepository repository;

  const GetJuzDetail(this.repository);

  Future<Either<Failure, JuzDetail>> call({required int juzNumber, required String translationEdition}) =>
      repository.getJuzDetail(juzNumber: juzNumber, translationEdition: translationEdition);
}
