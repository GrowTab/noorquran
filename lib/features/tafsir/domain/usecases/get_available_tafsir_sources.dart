import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/tafsir_source.dart';
import '../repositories/tafsir_repository.dart';

class GetAvailableTafsirSources {
  final TafsirRepository repository;

  const GetAvailableTafsirSources(this.repository);

  Future<Either<Failure, List<TafsirSource>>> call() => repository.getAvailableTafsirSources();
}
