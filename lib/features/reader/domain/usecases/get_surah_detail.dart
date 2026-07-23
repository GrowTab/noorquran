import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah_detail.dart';
import '../repositories/reader_repository.dart';

/// Fetches a Surah's full Arabic text + translation for the Reader screen.
class GetSurahDetail {
  final ReaderRepository repository;

  const GetSurahDetail(this.repository);

  Future<Either<Failure, SurahDetail>> call({
    required int surahNumber,
    required String translationEdition,
  }) =>
      repository.getSurahDetail(surahNumber: surahNumber, translationEdition: translationEdition);
}
