import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah_detail.dart';

abstract class ReaderRepository {
  Future<Either<Failure, SurahDetail>> getSurahDetail({
    required int surahNumber,
    required String translationEdition,
  });
}
