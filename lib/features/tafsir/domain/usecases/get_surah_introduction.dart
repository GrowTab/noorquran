import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah_introduction.dart';
import '../repositories/tafsir_repository.dart';

class GetSurahIntroduction {
  final TafsirRepository repository;

  const GetSurahIntroduction(this.repository);

  Future<Either<Failure, SurahIntroduction>> call(int surahNumber) =>
      repository.getSurahIntroduction(surahNumber);
}
