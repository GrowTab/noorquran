import '../entities/root_word.dart';

/// Root words are bundled static reference data — no network, no
/// persistence.
abstract class RootWordRepository {
  List<RootWord> getRootWords();

  RootWord? getRootWordById(String id);
}
