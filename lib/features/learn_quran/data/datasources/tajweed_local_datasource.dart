import '../../domain/entities/tajweed_rule.dart';

/// Static seed data for the Tajweed rules covered by Module 5, spanning
/// Makharij (articulation points), Sifaat (letter characteristics), and the
/// core recitation rules (Ghunnah, Qalqalah, Ikhfa, Idgham, Iqlab, Madd).
abstract class TajweedLocalDataSource {
  List<TajweedRule> getAllRules();
}

class TajweedLocalDataSourceImpl implements TajweedLocalDataSource {
  const TajweedLocalDataSourceImpl();

  @override
  List<TajweedRule> getAllRules() => _rules;

  static const List<TajweedRule> _rules = [
    TajweedRule(
      id: 'makharij_throat',
      name: 'Makharij: The Throat (Al-Halq)',
      category: 'Makharij',
      description: 'The three articulation points inside the throat, each producing a distinct set of letters.',
      ruleExplanation:
          'The throat has three Makharij: the deepest part produces Hamza (ء) and Haa (ه); the middle produces '
          '\'Ayn (ع) and Haa (ح); and the part nearest the mouth produces Ghayn (غ) and Khaa (خ). Each pair must '
          'be distinguished clearly — confusing them changes the meaning of a word entirely.',
      exampleAyahArabic: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
      exampleAyahTransliteration: 'Alhamdu lillahi rabbi al-\'alameen',
      highlightedLetterIndices: [1, 12],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/makharij_throat.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/makharij_throat_comparison.mp3',
    ),
    TajweedRule(
      id: 'makharij_tongue',
      name: 'Makharij: The Tongue (Al-Lisan)',
      category: 'Makharij',
      description: 'The largest group of articulation points, covering most Arabic letters along the tongue.',
      ruleExplanation:
          'Ten Makharij run from the base of the tongue to its tip: Qaf and Kaf at the back against the soft '
          'palate; Jeem, Sheen, and Yaa in the middle against the hard palate; Daad along the tongue\'s edge; '
          'Laam, Noon, and Raa near the tip; and Taa, Daal, Taa\' along with Seen, Zaay, Saad, and Thaa, Dhaal, '
          'Dhaa formed at the very tip against the teeth.',
      exampleAyahArabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
      exampleAyahTransliteration: 'Qul huwa Allahu ahad',
      highlightedLetterIndices: [0, 6],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/makharij_tongue.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/makharij_tongue_comparison.mp3',
    ),
    TajweedRule(
      id: 'makharij_lips_nasal',
      name: 'Makharij: The Lips (Ash-Shafatayn) & Nasal Cavity',
      category: 'Makharij',
      description: 'Letters formed at the lips, plus the nasal cavity used for every Ghunnah sound.',
      ruleExplanation:
          'Faa is produced from the inner lower lip meeting the upper front teeth; Baa, Meem, and Waw are '
          'produced with both lips. The nasal cavity (Al-Khayshoom) is a separate Makhraj on its own — it is the '
          'source of every Ghunnah, whether from Noon, Meem, Idgham, or Ikhfa.',
      exampleAyahArabic: 'وَمَا أَرْسَلْنَاكَ إِلَّا رَحْمَةً لِّلْعَالَمِينَ',
      exampleAyahTransliteration: 'Wa ma arsalnaka illa rahmatan lil-\'alameen',
      highlightedLetterIndices: [1, 2],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/makharij_lips_nasal.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/makharij_lips_nasal_comparison.mp3',
    ),
    TajweedRule(
      id: 'sifaat_hams_jahr',
      name: 'Sifaat: Hams & Jahr (Breath vs. Voice)',
      category: 'Sifaat',
      description: 'Whether a letter is pronounced with an audible breath (Hams) or a strong, breathless voice (Jahr).',
      ruleExplanation:
          'The 10 Hams letters (ف ح ث ه ش خ ص س ك ت, remembered by "فحثه شخص سكت") release a puff of breath '
          'because the vocal cords stay relaxed. The remaining 18 letters are Jahr — the vocal cords vibrate '
          'fully, producing a firmer, breathless sound. Mixing the two changes a letter\'s character noticeably.',
      exampleAyahArabic: 'فَصَلِّ لِرَبِّكَ وَانْحَرْ',
      exampleAyahTransliteration: 'Fasalli lirabbika wanhar',
      highlightedLetterIndices: [0, 8],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/sifaat_hams_jahr.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/sifaat_hams_jahr_comparison.mp3',
    ),
    TajweedRule(
      id: 'sifaat_shiddah_rikhawah',
      name: 'Sifaat: Shiddah, Rikhawah & Tawassut (Firmness)',
      category: 'Sifaat',
      description: 'How freely the sound flows: fully stopped, fully flowing, or in between.',
      ruleExplanation:
          'Shiddah letters (أ ج د ق ط ب ك ت) fully stop the airflow. Rikhawah letters let the sound flow freely. '
          'Five letters — Tawassut (ل ن ع م ر) — sit between the two, neither stopping nor flowing completely. '
          'Recognizing which group a letter belongs to prevents over-hardening or over-softening it.',
      exampleAyahArabic: 'إِنَّا أَنزَلْنَاهُ فِي لَيْلَةِ الْقَدْرِ',
      exampleAyahTransliteration: 'Inna anzalnahu fee laylati al-qadr',
      highlightedLetterIndices: [0, 5],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/sifaat_shiddah_rikhawah.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/sifaat_shiddah_rikhawah_comparison.mp3',
    ),
    TajweedRule(
      id: 'sifaat_tafkheem_tarqeeq',
      name: 'Sifaat: Tafkheem & Tarqeeq (Heavy vs. Light)',
      category: 'Sifaat',
      description: 'Whether a letter is pronounced "heavy" (full-mouthed) or "light" (thin).',
      ruleExplanation:
          'The 7 Tafkheem (heavy) letters — خ ص ض غ ط ق ظ, remembered by "خص ضغط قظ" — are pronounced with the '
          'back of the tongue raised, filling the mouth with sound. Every other letter is Tarqeeq (light), kept '
          'thin and flat. Raa and Laam can shift between heavy and light depending on their vowel.',
      exampleAyahArabic: 'وَالضُّحَىٰ وَاللَّيْلِ إِذَا سَجَىٰ',
      exampleAyahTransliteration: 'Wa adh-dhuha wal-layli idha saja',
      highlightedLetterIndices: [1, 2],
      audioAssetPath: 'assets/audio/learn_quran/tajweed/sifaat_tafkheem_tarqeeq.mp3',
      comparisonAudioAssetPath: 'assets/audio/learn_quran/tajweed/sifaat_tafkheem_tarqeeq_comparison.mp3',
    ),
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
