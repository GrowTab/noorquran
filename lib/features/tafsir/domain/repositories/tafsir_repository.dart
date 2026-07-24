import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/surah_introduction.dart';
import '../entities/tafsir_content.dart';
import '../entities/tafsir_source.dart';
import '../entities/word_translation.dart';

abstract class TafsirRepository {
  Future<Either<Failure, List<TafsirSource>>> getAvailableTafsirSources();

  Future<Either<Failure, TafsirContent>> getTafsir({
    required int resourceId,
    required String verseKey,
  });

  Future<Either<Failure, SurahIntroduction>> getSurahIntroduction(int surahNumber);

  Future<Either<Failure, List<WordTranslation>>> getWordByWord(String verseKey);

  int? getPreferredTafsirSourceId();

  Future<void> setPreferredTafsirSourceId(int resourceId);
}
