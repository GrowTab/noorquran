import '../entities/root_word.dart';
import '../repositories/root_word_repository.dart';

class GetRootWords {
  final RootWordRepository repository;

  const GetRootWords(this.repository);

  List<RootWord> call() => repository.getRootWords();
}
