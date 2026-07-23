import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah.dart';

/// Contract for the Surah feature's data layer. The 114-surah list is
/// sourced from AlQuran Cloud and cached locally for offline browsing;
/// favorite status is purely local (no server concept of favorites).
abstract class SurahRepository {
  Future<Either<Failure, List<Surah>>> getAllSurahs();

  Future<Either<Failure, Unit>> toggleFavorite(int surahNumber);

  Future<Either<Failure, List<int>>> getFavoriteSurahNumbers();
}
