import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/word_audio/domain/arabic_word_utils.dart';

void main() {
  const bismillah = 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ';

  group('splitArabicWords', () {
    test('splits on whitespace', () {
      expect(splitArabicWords(bismillah).length, 4);
    });

    test('glues stand alone marks to the previous word', () {
      final words = splitArabicWords('الٓمٓ ۚ ذَٰلِكَ');
      expect(words.length, 2);
      expect(words.first.contains('ۚ'), isTrue);
    });

    test('empty text gives no words', () {
      expect(splitArabicWords('   '), isEmpty);
    });
  });

  group('bismillahPrefixWordCount', () {
    final withPrefix = splitArabicWords('$bismillah الٓمٓ');

    test('detects the prefix on ayah 1 of a normal surah', () {
      expect(bismillahPrefixWordCount(withPrefix, surahNumber: 2, ayahNumber: 1), 4);
    });

    test('ignores Al-Fatiha, At-Tawbah and later ayahs', () {
      expect(bismillahPrefixWordCount(splitArabicWords(bismillah), surahNumber: 1, ayahNumber: 1), 0);
      expect(bismillahPrefixWordCount(withPrefix, surahNumber: 9, ayahNumber: 1), 0);
      expect(bismillahPrefixWordCount(withPrefix, surahNumber: 2, ayahNumber: 2), 0);
    });
  });

  group('estimateWordIndex', () {
    final words = ['ab', 'cdefgh', 'ij'].map((w) => w.replaceAll(RegExp('[a-j]'), 'ب')).toList();

    test('returns null without a duration', () {
      expect(estimateWordIndex(words: words, position: Duration.zero, duration: null), isNull);
    });

    test('starts on the first word and ends on the last', () {
      const d = Duration(seconds: 10);
      expect(estimateWordIndex(words: words, position: Duration.zero, duration: d), 0);
      expect(estimateWordIndex(words: words, position: const Duration(seconds: 10), duration: d), 2);
    });

    test('moves forward monotonically', () {
      const d = Duration(seconds: 10);
      var last = -1;
      for (var ms = 0; ms <= 10000; ms += 250) {
        final i = estimateWordIndex(words: words, position: Duration(milliseconds: ms), duration: d)!;
        expect(i >= last, isTrue);
        last = i;
      }
      expect(last, 2);
    });

    test('skips the prefix words', () {
      const d = Duration(seconds: 10);
      expect(estimateWordIndex(words: words, position: Duration.zero, duration: d, firstWord: 1), 1);
    });
  });

  test('wordAudioUrl pads to three digits', () {
    expect(
      wordAudioUrl(surahNumber: 2, ayahNumber: 255, wordPosition: 7),
      'https://audio.qurancdn.com/wbw/002_255_007.mp3',
    );
  });
}
