import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/recitation_checker/domain/recitation_compare.dart';
import 'package:noor_quran/features/word_audio/domain/arabic_word_utils.dart';

void main() {
  // Al Fatihah 1:2 in Uthmani script and as a speech engine would spell it.
  const ayah = 'ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَٰلَمِينَ';
  final words = splitArabicWords(ayah);

  test('perfect recitation scores 100 percent', () {
    final r = compareRecitation(expectedWords: words, spokenText: 'الحمد لله رب العالمين');
    expect(r.words.every((w) => w.status == WordStatus.correct), isTrue);
    expect(r.extraWords, 0);
    expect(r.score, 1);
  });

  test('a skipped word is reported as missed', () {
    final r = compareRecitation(expectedWords: words, spokenText: 'الحمد لله العالمين');
    expect(r.words.length, 4);
    expect(r.words[2].status, WordStatus.missed);
    expect(r.words[3].status, WordStatus.correct);
  });

  test('a different word is not counted as correct', () {
    final r = compareRecitation(expectedWords: words, spokenText: 'الحمد لله ملك العالمين');
    expect(r.words[2].status, isNot(WordStatus.correct));
    expect(r.words[2].status, isNot(WordStatus.missed));
  });

  test('extra words are counted', () {
    final r = compareRecitation(expectedWords: words, spokenText: 'الحمد لله رب رب العالمين');
    expect(r.extraWords, 1);
    expect(r.correct, 4);
  });

  test('silence marks everything missed', () {
    final r = compareRecitation(expectedWords: words, spokenText: '');
    expect(r.words.every((w) => w.status == WordStatus.missed), isTrue);
    expect(r.score, 0);
  });

  test('similarity basics', () {
    expect(wordSimilarity('abc', 'abc'), 1);
    expect(wordSimilarity('abc', 'xyz'), 0);
  });
}
