import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah.dart';

abstract class SurahRepository {
  Future<Either<Failure, List<Surah>>> getAllSurahs();

  Future<Either<Failure, Unit>> toggleFavorite(int surahNumber);

  Future<Either<Failure, List<int>>> getFavoriteSurahNumbers();
}
