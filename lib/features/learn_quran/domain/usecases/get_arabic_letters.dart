import '../entities/arabic_letter.dart';
import '../repositories/learn_quran_repository.dart';

class GetArabicLetters {
  final LearnQuranRepository repository;

  const GetArabicLetters(this.repository);

  List<ArabicLetter> call() => repository.getAllLetters();
}
