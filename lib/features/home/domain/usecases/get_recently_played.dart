import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah_summary.dart';
import '../repositories/home_repository.dart';

/// Fetches the "Recently Played" audio list for the Home screen.
class GetRecentlyPlayed {
  final HomeRepository repository;

  const GetRecentlyPlayed(this.repository);

  Future<Either<Failure, List<SurahSummary>>> call() => repository.getRecentlyPlayed();
}
