import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../repositories/surah_repository.dart';

class ToggleFavoriteSurah {
  final SurahRepository repository;

  const ToggleFavoriteSurah(this.repository);

  Future<Either<Failure, Unit>> call(int surahNumber) => repository.toggleFavorite(surahNumber);
}
