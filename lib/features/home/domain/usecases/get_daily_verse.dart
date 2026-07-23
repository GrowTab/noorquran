import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/daily_verse.dart';
import '../repositories/home_repository.dart';

/// Fetches today's featured Ayah for the Home screen's Daily Verse card.
class GetDailyVerse {
  final HomeRepository repository;

  const GetDailyVerse(this.repository);

  Future<Either<Failure, DailyVerse>> call() => repository.getDailyVerse();
}
