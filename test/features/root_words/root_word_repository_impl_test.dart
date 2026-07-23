import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/root_words/data/constants/root_words_data.dart';
import 'package:noor_quran/features/root_words/data/repositories/root_word_repository_impl.dart';

void main() {
  const repository = RootWordRepositoryImpl();

  test('getRootWords returns every bundled root', () {
    expect(repository.getRootWords(), same(kRootWordsData));
  });

  test('root ids are unique', () {
    final ids = kRootWordsData.map((r) => r.id).toSet();
    expect(ids.length, kRootWordsData.length);
  });

  test('every root has derived words and occurrences', () {
    for (final root in kRootWordsData) {
      expect(root.derivedWords, isNotEmpty, reason: root.id);
      expect(root.occurrences, isNotEmpty, reason: root.id);
    }
  });

  test('getRootWordById finds an existing root', () {
    final root = repository.getRootWordById('rhm');
    expect(root, isNotNull);
    expect(root!.rootTransliteration, 'R-H-M');
  });

  test('getRootWordById returns null for an unknown id', () {
    expect(repository.getRootWordById('nonexistent'), isNull);
  });
}
