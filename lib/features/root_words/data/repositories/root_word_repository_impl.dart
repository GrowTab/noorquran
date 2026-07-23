import '../../domain/entities/root_word.dart';
import '../../domain/repositories/root_word_repository.dart';
import '../constants/root_words_data.dart';

class RootWordRepositoryImpl implements RootWordRepository {
  const RootWordRepositoryImpl();

  @override
  List<RootWord> getRootWords() => kRootWordsData;

  @override
  RootWord? getRootWordById(String id) {
    for (final root in kRootWordsData) {
      if (root.id == id) return root;
    }
    return null;
  }
}
