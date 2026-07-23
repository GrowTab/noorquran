import '../../domain/entities/tajweed_rule.dart';

/// Static seed data for the 6 Tajweed rules covered by Module 5.
abstract class TajweedLocalDataSource {
  List<TajweedRule> getAllRules();
}

class TajweedLocalDataSourceImpl implements TajweedLocalDataSource {
  const TajweedLocalDataSourceImpl();

  @override
  List<TajweedRule> getAllRules() => _rules;

  static const List<TajweedRule> _rules = [
    TajweedRule(
      id: 'ghunnah',
      name: 'Ghunnah',
      category: 'Nasalization',
      description: 'A nasal humming sound held for about two counts, produced from the nose.',
      ruleExplanation:
          'Ghunnah occurs whenever Noon or Meem carries a Shaddah, or when Noon Sakinah/Tanween meets certain '
          'letters. The sound resonates through the nose rather than the mouth.',
      exampleAyahArabic: 'إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ',
      exampleAyahTransliteration: 'Inna a\'taynaka al-kawthar',
      highlightedLetterIndices: [1, 2],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/ghunnah.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/ghunnah_comparison.mp3',
    ),
    TajweedRule(
      id: 'qalqalah',
      name: 'Qalqalah',
      category: 'Echoing',
      description: 'A brief, bouncing echo produced when one of the 5 Qalqalah letters carries a Sukoon.',
      ruleExplanation:
          'The letters Qaf, Taa, Baa, Jeem, and Dal (ق ط ب ج د), when they carry Sukoon, are pronounced with a '
          'slight bounce or echo instead of a flat stop.',
      exampleAyahArabic: 'وَتَبَّ',
      exampleAyahTransliteration: 'Wa tabb',
      highlightedLetterIndices: [3],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/qalqalah.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/qalqalah_comparison.mp3',
    ),
    TajweedRule(
      id: 'ikhfa',
      name: 'Ikhfa',
      category: 'Concealment',
      description: 'A hidden, nasalized pronunciation of Noon Sakinah before certain letters.',
      ruleExplanation:
          'When Noon Sakinah or Tanween is followed by one of 15 specific letters, its sound is "concealed" — '
          'pronounced neither fully clear nor fully merged, with a light nasal tone.',
      exampleAyahArabic: 'مِن شَرِّ مَا خَلَقَ',
      exampleAyahTransliteration: 'Min sharri ma khalaq',
      highlightedLetterIndices: [2],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/ikhfa.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/ikhfa_comparison.mp3',
    ),
    TajweedRule(
      id: 'idgham',
      name: 'Idgham',
      category: 'Merging',
      description: 'A full merging of Noon Sakinah into the following letter, dropping its own sound entirely.',
      ruleExplanation:
          'When Noon Sakinah or Tanween is followed by one of the letters of Idgham (ي ر م ل و ن), it merges '
          'completely into that letter, sometimes with Ghunnah and sometimes without.',
      exampleAyahArabic: 'مَن يَقُولُ',
      exampleAyahTransliteration: 'Man yaquulu',
      highlightedLetterIndices: [2],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/idgham.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/idgham_comparison.mp3',
    ),
    TajweedRule(
      id: 'iqlab',
      name: 'Iqlab',
      category: 'Conversion',
      description: 'Converts the sound of Noon Sakinah into a Meem sound when followed by Baa.',
      ruleExplanation:
          'When Noon Sakinah or Tanween is directly followed by the letter Baa (ب), its sound is converted into '
          'a Meem sound, accompanied by Ghunnah.',
      exampleAyahArabic: 'مِن بَعْدِ',
      exampleAyahTransliteration: 'Mim ba\'di',
      highlightedLetterIndices: [2],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/iqlab.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/iqlab_comparison.mp3',
    ),
    TajweedRule(
      id: 'madd',
      name: 'Madd',
      category: 'Elongation',
      description: 'Prolongs a vowel sound for an extra 2, 4, or 6 counts depending on the type.',
      ruleExplanation:
          'Madd occurs with the letters Alif, Waw, and Ya when preceded by a matching short vowel, stretching '
          'the sound well beyond its natural length.',
      exampleAyahArabic: 'الرَّحْمٰنِ الرَّحِيمِ',
      exampleAyahTransliteration: 'Ar-rahmani ar-raheem',
      highlightedLetterIndices: [4, 12],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/madd.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/madd_comparison.mp3',
    ),
  ];
}
