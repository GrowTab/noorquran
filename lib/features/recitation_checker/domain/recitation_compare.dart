import '../../word_audio/domain/arabic_word_utils.dart';

/// Compares what the speech recognizer heard with the words of an ayah.
///
/// This checks WORDS (did you say each word, in order), not tajweed. Speech
/// engines return plain modern spelling without vowel marks, so both sides
/// are reduced to base letters and compared with some tolerance.
enum WordStatus { correct, close, wrong, missed }

class WordCheck {
  final String expected;
  final String? heard;
  final WordStatus status;

  const WordCheck({required this.expected, required this.heard, required this.status});
}

class RecitationResult {
  final List<WordCheck> words;
  final int extraWords;

  const RecitationResult({required this.words, required this.extraWords});

  int get correct => words.where((w) => w.status == WordStatus.correct).length;
  int get close => words.where((w) => w.status == WordStatus.close).length;

  /// 0 to 1: correct words count fully, close words count half.
  double get score => words.isEmpty ? 0 : (correct + 0.5 * close) / words.length;
}

/// Folds spelling variants that speech engines and the Uthmani script differ on.
String normalizeForCompare(String word) {
  final base = normalizeArabicLetters(word);
  final b = StringBuffer();
  for (final rune in base.runes) {
    switch (rune) {
      case 0x0623: // alef with hamza above
      case 0x0625: // alef with hamza below
      case 0x0622: // alef with madda
        b.writeCharCode(0x0627);
      case 0x0649: // alef maksura
        b.writeCharCode(0x064A);
      case 0x0629: // teh marbuta
        b.writeCharCode(0x0647);
      case 0x0624: // waw with hamza
        b.writeCharCode(0x0648);
      case 0x0626: // yeh with hamza
        b.writeCharCode(0x064A);
      case 0x0621: // standalone hamza: engines often drop it
        break;
      default:
        b.writeCharCode(rune);
    }
  }
  return b.toString();
}

int _levenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;
  var prev = List<int>.generate(b.length + 1, (i) => i);
  for (var i = 1; i <= a.length; i++) {
    final curr = List<int>.filled(b.length + 1, 0);
    curr[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      final v = prev[j] + 1;
      final w = curr[j - 1] + 1;
      final x = prev[j - 1] + cost;
      curr[j] = v < w ? (v < x ? v : x) : (w < x ? w : x);
    }
    prev = curr;
  }
  return prev[b.length];
}

/// 1 for identical, 0 for nothing in common.
double wordSimilarity(String a, String b) {
  if (a.isEmpty && b.isEmpty) return 1;
  final longest = a.length > b.length ? a.length : b.length;
  if (longest == 0) return 1;
  return 1 - _levenshtein(a, b) / longest;
}

const double _correctAt = 0.85;
const double _closeAt = 0.6;

RecitationResult compareRecitation({required List<String> expectedWords, required String spokenText}) {
  final expected = expectedWords.map(normalizeForCompare).toList();
  final spoken = spokenText
      .split(RegExp(r'\s+'))
      .map(normalizeForCompare)
      .where((w) => w.isNotEmpty)
      .toList();
  final spokenOriginal = spokenText.split(RegExp(r'\s+')).where((w) => normalizeForCompare(w).isNotEmpty).toList();

  final n = expected.length;
  final m = spoken.length;

  // dp[i][j]: cheapest way to align the first i expected and first j spoken words.
  const missCost = 1.0;
  const extraCost = 0.6;
  double subCost(int i, int j) {
    final sim = wordSimilarity(expected[i], spoken[j]);
    return sim >= _closeAt ? (1 - sim) : 1.4;
  }

  final dp = List.generate(n + 1, (_) => List<double>.filled(m + 1, 0));
  for (var i = 1; i <= n; i++) {
    dp[i][0] = i * missCost;
  }
  for (var j = 1; j <= m; j++) {
    dp[0][j] = j * extraCost;
  }
  for (var i = 1; i <= n; i++) {
    for (var j = 1; j <= m; j++) {
      final sub = dp[i - 1][j - 1] + subCost(i - 1, j - 1);
      final miss = dp[i - 1][j] + missCost;
      final extra = dp[i][j - 1] + extraCost;
      dp[i][j] = sub <= miss ? (sub <= extra ? sub : extra) : (miss <= extra ? miss : extra);
    }
  }

  final checks = List<WordCheck?>.filled(n, null);
  var extras = 0;
  var i = n, j = m;
  while (i > 0 || j > 0) {
    if (i > 0 && j > 0 && (dp[i][j] - (dp[i - 1][j - 1] + subCost(i - 1, j - 1))).abs() < 1e-9) {
      final sim = wordSimilarity(expected[i - 1], spoken[j - 1]);
      checks[i - 1] = WordCheck(
        expected: expectedWords[i - 1],
        heard: spokenOriginal[j - 1],
        status: sim >= _correctAt ? WordStatus.correct : (sim >= _closeAt ? WordStatus.close : WordStatus.wrong),
      );
      i--;
      j--;
    } else if (i > 0 && (dp[i][j] - (dp[i - 1][j] + missCost)).abs() < 1e-9) {
      checks[i - 1] = WordCheck(expected: expectedWords[i - 1], heard: null, status: WordStatus.missed);
      i--;
    } else {
      extras++;
      j--;
    }
  }

  return RecitationResult(words: checks.whereType<WordCheck>().toList(), extraWords: extras);
}
