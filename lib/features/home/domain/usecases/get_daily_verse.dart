import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/daily_verse.dart';
import '../repositories/home_repository.dart';

class GetDailyVerse {
  final HomeRepository repository;

  const GetDailyVerse(this.repository);

  Future<Either<Failure, DailyVerse>> call({required String translationEdition}) =>
      repository.getDailyVerse(translationEdition: translationEdition);
}
