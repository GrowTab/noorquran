import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/word_translation.dart';
import '../repositories/tafsir_repository.dart';

class GetWordByWord {
  final TafsirRepository repository;

  const GetWordByWord(this.repository);

  Future<Either<Failure, List<WordTranslation>>> call(String verseKey) => repository.getWordByWord(verseKey);
}
