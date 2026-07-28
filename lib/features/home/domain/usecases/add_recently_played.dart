import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah_summary.dart';
import '../repositories/home_repository.dart';

class AddRecentlyPlayed {
  final HomeRepository repository;

  const AddRecentlyPlayed(this.repository);

  Future<Either<Failure, Unit>> call(SurahSummary surah) => repository.addRecentlyPlayed(surah);
}
