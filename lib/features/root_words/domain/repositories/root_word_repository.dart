import '../entities/root_word.dart';

abstract class RootWordRepository {
  List<RootWord> getRootWords();

  RootWord? getRootWordById(String id);
}
