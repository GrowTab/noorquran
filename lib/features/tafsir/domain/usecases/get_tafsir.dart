import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/tafsir_content.dart';
import '../repositories/tafsir_repository.dart';

class GetTafsir {
  final TafsirRepository repository;

  const GetTafsir(this.repository);

  Future<Either<Failure, TafsirContent>> call({required int resourceId, required String verseKey}) =>
      repository.getTafsir(resourceId: resourceId, verseKey: verseKey);
}
