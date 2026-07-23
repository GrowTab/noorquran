import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah_detail.dart';

/// Contract for fetching a Surah's Arabic text + translation for the Reader
/// screen. Backed by `GET /surah/{n}/{edition}` on AlQuran Cloud, called
/// once per edition and merged; both responses are cached by Dio for
/// offline re-reads.
abstract class ReaderRepository {
  Future<Either<Failure, SurahDetail>> getSurahDetail({
    required int surahNumber,
    required String translationEdition,
  });
}
