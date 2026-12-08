/// Pure helpers for word by word recitation: splitting an ayah into words,
/// working around the Bismillah that some Quran editions prepend to the first
/// ayah of a surah, and estimating which word is being recited right now.
library;

bool _isBaseLetter(int rune) => (rune >= 0x0621 && rune <= 0x064A) || (rune >= 0x0671 && rune <= 0x06D3);

bool _hasLetter(String token) => token.runes.any(_isBaseLetter);

/// Splits Quran text into words.
///
/// Tokens that contain no letters at all (stand alone stop marks such as
/// small high signs) are glued to the previous word so the word count lines up
/// with the word by word audio, which numbers real words only.
List<String> splitArabicWords(String text) {
  final tokens = text.trim().split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
  final words = <String>[];
  for (final token in tokens) {
    if (!_hasLetter(token) && words.isNotEmpty) {
      words[words.length - 1] = '${words.last} $token';
    } else {
      words.add(token);
    }
  }
  return words;
}

/// Keeps only base letters and folds alef wasla into a plain alef, so
/// differently vowelled spellings of the same word compare equal.
String normalizeArabicLetters(String word) {
  final buffer = StringBuffer();
  for (final rune in word.runes) {
    if (!_isBaseLetter(rune)) continue;
    buffer.writeCharCode(rune == 0x0671 ? 0x0627 : rune);
  }
  return buffer.toString();
}

const String _bismillahNormalized = 'بسم الله الرحمن الرحيم';

/// Number of leading words that are the Bismillah prefixed to ayah 1 of a
/// surah (0 when there is none). The per ayah recitation audio does not
/// contain it, so it must not take part in highlighting.
int bismillahPrefixWordCount(List<String> words, {required int surahNumber, required int ayahNumber}) {
  if (ayahNumber != 1 || surahNumber == 1 || surahNumber == 9 || words.length <= 4) return 0;
  final firstFour = words.take(4).map(normalizeArabicLetters).join(' ');
  return firstFour == _bismillahNormalized ? 4 : 0;
}

/// Relative time a word takes to recite: letters, plus extra for shadda
/// (doubled letter), madd and dagger alef (lengthened vowels).
double wordWeight(String word) {
  var weight = 0.0;
  for (final rune in word.runes) {
    if (_isBaseLetter(rune)) {
      weight += 1;
    } else if (rune == 0x0651 || rune == 0x0670) {
      weight += 1;
    } else if (rune == 0x0653) {
      weight += 2;
    }
  }
  return weight < 1 ? 1 : weight;
}

/// Estimates the index (into [words]) of the word being recited at
/// [position], given the total [duration] of the ayah audio.
///
/// The recitation files carry no word timestamps, so time is shared between
/// the words in proportion to [wordWeight]. Words before [firstWord] (the
/// Bismillah prefix) are skipped. Returns null when the position cannot be
/// mapped (unknown duration, or nothing to highlight).
int? estimateWordIndex({
  required List<String> words,
  required Duration position,
  required Duration? duration,
  int firstWord = 0,
}) {
  if (duration == null || duration <= Duration.zero) return null;
  if (firstWord < 0 || firstWord >= words.length) return null;

  final totalMs = duration.inMilliseconds.toDouble();
  final startMs = totalMs * 0.04;
  final endMs = totalMs * 0.97;
  final positionMs = position.inMilliseconds.toDouble();
  if (positionMs <= startMs) return firstWord;
  if (positionMs >= endMs) return words.length - 1;

  final weights = [for (var i = firstWord; i < words.length; i++) wordWeight(words[i])];
  final total = weights.fold<double>(0, (a, b) => a + b);
  final target = ((positionMs - startMs) / (endMs - startMs)) * total;

  var cumulative = 0.0;
  for (var i = 0; i < weights.length; i++) {
    cumulative += weights[i];
    if (target < cumulative) return firstWord + i;
  }
  return words.length - 1;
}

String _pad3(int n) => n.toString().padLeft(3, '0');

/// URL of the recording of a single word on the Quran.com word by word CDN.
/// [wordPosition] is 1 based.
String wordAudioUrl({required int surahNumber, required int ayahNumber, required int wordPosition}) =>
    'https://audio.qurancdn.com/wbw/${_pad3(surahNumber)}_${_pad3(ayahNumber)}_${_pad3(wordPosition)}.mp3';
