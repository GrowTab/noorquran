import '../../domain/entities/reading_passage.dart';
import '../../domain/entities/reading_word.dart';
import 'surah_lessons_local_datasource.dart';

/// Static seed data for Module 7 (Interactive Reading): a graded ladder that
/// starts at 2-letter words and works up to full Surahs (the latter derived
/// from Module 8's canonical Surah word lists rather than duplicating text,
/// per the shared-content note in the task spec). Ordering in [getAllPassages]
/// is the intended learning sequence, from easiest to hardest.
abstract class ReadingPassagesLocalDataSource {
  List<ReadingPassage> getAllPassages();
}

class ReadingPassagesLocalDataSourceImpl implements ReadingPassagesLocalDataSource {
  final SurahLessonsLocalDataSource _surahsDataSource;

  const ReadingPassagesLocalDataSourceImpl(this._surahsDataSource);

  static ReadingWord _w(String id, String arabic, String transliteration, String translation) => ReadingWord(
        id: id,
        arabic: arabic,
        transliteration: transliteration,
        translation: translation,
        audioAssetPath: 'assets/audio/learn_quran/reading/$id.mp3',
      );

  static final List<ReadingPassage> _twoLetterWords = [
    ReadingPassage(
      id: 'reading_two_letter_1',
      title: '2-Letter Words: Part 1',
      words: [
        _w('two_1_1', 'مَنْ', 'man', 'who'),
        _w('two_1_2', 'لَكَ', 'laka', 'for you'),
        _w('two_1_3', 'بِهِ', 'bihi', 'with it'),
        _w('two_1_4', 'فِي', 'fee', 'in'),
        _w('two_1_5', 'لَهُ', 'lahu', 'for him'),
        _w('two_1_6', 'مِنْ', 'min', 'from'),
        _w('two_1_7', 'إِنْ', 'in', 'if'),
        _w('two_1_8', 'أَنْ', 'an', 'that'),
      ],
    ),
    ReadingPassage(
      id: 'reading_two_letter_2',
      title: '2-Letter Words: Part 2',
      words: [
        _w('two_2_1', 'لَا', 'la', 'no/not'),
        _w('two_2_2', 'ذَا', 'dha', 'this'),
        _w('two_2_3', 'مَا', 'ma', 'what'),
        _w('two_2_4', 'بَلْ', 'bal', 'rather'),
        _w('two_2_5', 'قَدْ', 'qad', 'indeed'),
        _w('two_2_6', 'هَلْ', 'hal', 'is/does'),
        _w('two_2_7', 'كَمْ', 'kam', 'how much'),
        _w('two_2_8', 'أَوْ', 'aw', 'or'),
      ],
    ),
  ];

  static final List<ReadingPassage> _threeLetterWords = [
    ReadingPassage(
      id: 'reading_three_letter_1',
      title: '3-Letter Words: Part 1',
      words: [
        _w('three_1_1', 'رَبّ', 'rabb', 'Lord'),
        _w('three_1_2', 'قَلْب', 'qalb', 'heart'),
        _w('three_1_3', 'عِلْم', 'ilm', 'knowledge'),
        _w('three_1_4', 'كِتَاب', 'kitab', 'book'),
        _w('three_1_5', 'نُور', 'noor', 'light'),
        _w('three_1_6', 'سَلَام', 'salam', 'peace'),
        _w('three_1_7', 'حَمْد', 'hamd', 'praise'),
        _w('three_1_8', 'صَبْر', 'sabr', 'patience'),
      ],
    ),
    ReadingPassage(
      id: 'reading_three_letter_2',
      title: '3-Letter Words: Part 2',
      words: [
        _w('three_2_1', 'رَحْمَة', 'rahmah', 'mercy'),
        _w('three_2_2', 'جَنَّة', 'jannah', 'paradise'),
        _w('three_2_3', 'دِين', 'deen', 'religion/way of life'),
        _w('three_2_4', 'يَوْم', 'yawm', 'day'),
        _w('three_2_5', 'أَرْض', 'ard', 'earth'),
        _w('three_2_6', 'سَمَاء', 'sama', 'sky'),
        _w('three_2_7', 'مَاء', 'maa', 'water'),
        _w('three_2_8', 'نَفْس', 'nafs', 'soul/self'),
      ],
    ),
  ];

  static final List<ReadingPassage> _quranicWords = [
    ReadingPassage(
      id: 'reading_quranic_words_1',
      title: 'Common Quranic Words: Part 1',
      words: [
        _w('qw_1_1', 'اللَّهُ', 'Allah', 'God'),
        _w('qw_1_2', 'الرَّحْمَٰنُ', 'Ar-Rahman', 'The Most Merciful'),
        _w('qw_1_3', 'الرَّحِيمُ', 'Ar-Raheem', 'The Most Compassionate'),
        _w('qw_1_4', 'الْعَالَمِينَ', 'al-\'alameen', 'the worlds'),
        _w('qw_1_5', 'الصِّرَاطَ', 'as-sirat', 'the path'),
        _w('qw_1_6', 'الْمُسْتَقِيمَ', 'al-mustaqeem', 'the straight'),
        _w('qw_1_7', 'نَسْتَعِينُ', 'nasta\'een', 'we seek help'),
        _w('qw_1_8', 'نَعْبُدُ', 'na\'budu', 'we worship'),
      ],
    ),
    ReadingPassage(
      id: 'reading_quranic_words_2',
      title: 'Common Quranic Words: Part 2',
      words: [
        _w('qw_2_1', 'الْمُتَّقِينَ', 'al-muttaqeen', 'the God-conscious'),
        _w('qw_2_2', 'الصَّالِحَاتِ', 'as-salihat', 'righteous deeds'),
        _w('qw_2_3', 'يُؤْمِنُونَ', 'yu\'minoon', 'they believe'),
        _w('qw_2_4', 'الْغَيْبِ', 'al-ghayb', 'the unseen'),
        _w('qw_2_5', 'الصَّلَاةَ', 'as-salah', 'the prayer'),
        _w('qw_2_6', 'يُنفِقُونَ', 'yunfiqoon', 'they spend (in charity)'),
        _w('qw_2_7', 'الْمُفْلِحُونَ', 'al-muflihoon', 'the successful ones'),
        _w('qw_2_8', 'الْآخِرَةِ', 'al-akhirah', 'the hereafter'),
      ],
    ),
  ];

  @override
  List<ReadingPassage> getAllPassages() {
    final surahs = _surahsDataSource.getAllSurahs();
    ReadingPassage passageFromSurah(String surahId, String title) {
      final surah = surahs.firstWhere((s) => s.id == surahId);
      return ReadingPassage(
        id: 'reading_$surahId',
        title: title,
        words: [for (final line in surah.lines) ...line.words],
      );
    }

    return [
      ..._twoLetterWords,
      ..._threeLetterWords,
      ..._quranicWords,
      passageFromSurah('al_ikhlas', 'Al-Ikhlas (Sincerity)'),
      passageFromSurah('al_falaq', 'Al-Falaq (The Daybreak)'),
      passageFromSurah('an_nas', 'An-Nas (Mankind)'),
      passageFromSurah('al_fatiha', 'Al-Fatiha (The Opening)'),
    ];
  }
}
