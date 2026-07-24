import '../../domain/entities/reading_word.dart';
import '../../domain/entities/surah_lesson.dart';
import '../../domain/entities/surah_lesson_line.dart';

/// Static seed data for Module 8 (Learn Surahs): Al-Fatiha, Al-Ikhlas,
/// Al-Falaq, An-Nas, Al-Kawthar, Al-Asr, An-Nasr, and Quraysh, each broken
/// into line-by-line lessons with a word-by-word breakdown. Arabic text is
/// standard Uthmani-style; audio
/// assets are wired but not yet bundled (see [SurahLessonLine.audioAssetPath]
/// and each [ReadingWord.audioAssetPath]).
///
/// NOTE: per-word translations below are short simplified glosses (not full
/// scholarly word-for-word renderings) — a deliberate simplification so the
/// tappable word breakdown has *something* meaningful per word without
/// requiring a full morphological dataset.
abstract class SurahLessonsLocalDataSource {
  List<SurahLesson> getAllSurahs();
}

class SurahLessonsLocalDataSourceImpl implements SurahLessonsLocalDataSource {
  const SurahLessonsLocalDataSourceImpl();

  @override
  List<SurahLesson> getAllSurahs() => _surahs;

  static List<ReadingWord> _words(
    String lineId,
    String surahId,
    List<(String, String, String)> entries,
  ) {
    return [
      for (var i = 0; i < entries.length; i++)
        ReadingWord(
          id: '${lineId}_w$i',
          arabic: entries[i].$1,
          transliteration: entries[i].$2,
          translation: entries[i].$3,
          audioAssetPath: 'assets/audio/learn_quran/words/${surahId}_${lineId}_w$i.mp3',
        ),
    ];
  }

  static final List<SurahLesson> _surahs = [
    SurahLesson(
      id: 'al_fatiha',
      name: 'Al-Fatiha',
      lines: [
        SurahLessonLine(
          id: 'fatiha_1',
          arabic: 'بِسْمِ اللَّهِ الرَّحْمٰنِ الرَّحِيمِ',
          transliteration: 'Bismillahi ar-rahmani ar-raheem',
          translation: 'In the name of Allah, the Most Gracious, the Most Merciful.',
          words: _words('fatiha_1', 'al_fatiha', const [
            ('بِسْمِ', 'Bismi', 'In the name of'),
            ('اللَّهِ', 'Allahi', 'Allah'),
            ('الرَّحْمٰنِ', 'Ar-Rahmani', 'the Most Gracious'),
            ('الرَّحِيمِ', 'Ar-Raheem', 'the Most Merciful'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_fatiha_1.mp3',
        ),
        SurahLessonLine(
          id: 'fatiha_2',
          arabic: 'الْحَمْدُ لِلَّهِ رَبِّ الْعَالَمِينَ',
          transliteration: 'Alhamdu lillahi rabbil \'alameen',
          translation: 'All praise is due to Allah, Lord of the worlds.',
          words: _words('fatiha_2', 'al_fatiha', const [
            ('الْحَمْدُ', 'Alhamdu', 'All praise'),
            ('لِلَّهِ', 'Lillahi', 'is for Allah'),
            ('رَبِّ', 'Rabbi', 'Lord of'),
            ('الْعَالَمِينَ', 'Al-\'alameen', 'the worlds'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_fatiha_2.mp3',
        ),
        SurahLessonLine(
          id: 'fatiha_3',
          arabic: 'الرَّحْمٰنِ الرَّحِيمِ',
          transliteration: 'Ar-rahmani ar-raheem',
          translation: 'The Most Gracious, the Most Merciful.',
          words: _words('fatiha_3', 'al_fatiha', const [
            ('الرَّحْمٰنِ', 'Ar-Rahmani', 'The Most Gracious'),
            ('الرَّحِيمِ', 'Ar-Raheem', 'the Most Merciful'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_fatiha_3.mp3',
        ),
        SurahLessonLine(
          id: 'fatiha_4',
          arabic: 'مَالِكِ يَوْمِ الدِّينِ',
          transliteration: 'Maliki yawmid-deen',
          translation: 'Master of the Day of Judgment.',
          words: _words('fatiha_4', 'al_fatiha', const [
            ('مَالِكِ', 'Maliki', 'Master of'),
            ('يَوْمِ', 'Yawmi', 'the Day of'),
            ('الدِّينِ', 'Ad-Deen', 'Judgment'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_fatiha_4.mp3',
        ),
        SurahLessonLine(
          id: 'fatiha_5',
          arabic: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
          transliteration: 'Iyyaka na\'budu wa iyyaka nasta\'een',
          translation: 'You alone we worship, and You alone we ask for help.',
          words: _words('fatiha_5', 'al_fatiha', const [
            ('إِيَّاكَ', 'Iyyaka', 'You alone'),
            ('نَعْبُدُ', 'Na\'budu', 'we worship'),
            ('وَإِيَّاكَ', 'Wa iyyaka', 'and You alone'),
            ('نَسْتَعِينُ', 'Nasta\'een', 'we ask for help'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_fatiha_5.mp3',
        ),
        SurahLessonLine(
          id: 'fatiha_6',
          arabic: 'اهْدِنَا الصِّرَاطَ الْمُسْتَقِيمَ',
          transliteration: 'Ihdinas-siratal-mustaqeem',
          translation: 'Guide us to the straight path.',
          words: _words('fatiha_6', 'al_fatiha', const [
            ('اهْدِنَا', 'Ihdina', 'Guide us'),
            ('الصِّرَاطَ', 'As-sirata', 'to the path'),
            ('الْمُسْتَقِيمَ', 'Al-mustaqeem', 'the straight'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_fatiha_6.mp3',
        ),
        SurahLessonLine(
          id: 'fatiha_7',
          arabic: 'صِرَاطَ الَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوبِ عَلَيْهِمْ وَلَا الضَّالِّينَ',
          transliteration: 'Siratal-ladheena an\'amta \'alayhim ghayril-maghdoobi \'alayhim wa la ad-dalleen',
          translation:
              'The path of those You have blessed, not of those who have earned anger, nor of those who have gone astray.',
          words: _words('fatiha_7', 'al_fatiha', const [
            ('صِرَاطَ', 'Sirata', 'The path of'),
            ('الَّذِينَ', 'Al-ladheena', 'those who'),
            ('أَنْعَمْتَ', 'An\'amta', 'You have blessed'),
            ('عَلَيْهِمْ', '\'Alayhim', 'upon them'),
            ('غَيْرِ', 'Ghayri', 'not'),
            ('الْمَغْضُوبِ', 'Al-maghdoobi', 'those earning anger'),
            ('عَلَيْهِمْ', '\'Alayhim', 'upon them'),
            ('وَلَا', 'Wa la', 'and not'),
            ('الضَّالِّينَ', 'Ad-dalleen', 'those who go astray'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_fatiha_7.mp3',
        ),
      ],
    ),
    SurahLesson(
      id: 'al_ikhlas',
      name: 'Al-Ikhlas',
      lines: [
        SurahLessonLine(
          id: 'ikhlas_1',
          arabic: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
          transliteration: 'Qul huwa Allahu ahad',
          translation: 'Say: He is Allah, the One.',
          words: _words('ikhlas_1', 'al_ikhlas', const [
            ('قُلْ', 'Qul', 'Say'),
            ('هُوَ', 'Huwa', 'He is'),
            ('اللَّهُ', 'Allahu', 'Allah'),
            ('أَحَدٌ', 'Ahad', 'the One'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_ikhlas_1.mp3',
        ),
        SurahLessonLine(
          id: 'ikhlas_2',
          arabic: 'اللَّهُ الصَّمَدُ',
          transliteration: 'Allahus-samad',
          translation: 'Allah, the Eternal Refuge.',
          words: _words('ikhlas_2', 'al_ikhlas', const [
            ('اللَّهُ', 'Allahu', 'Allah'),
            ('الصَّمَدُ', 'As-samad', 'the Eternal Refuge'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_ikhlas_2.mp3',
        ),
        SurahLessonLine(
          id: 'ikhlas_3',
          arabic: 'لَمْ يَلِدْ وَلَمْ يُولَدْ',
          transliteration: 'Lam yalid wa lam yoolad',
          translation: 'He begets not, nor is He begotten.',
          words: _words('ikhlas_3', 'al_ikhlas', const [
            ('لَمْ', 'Lam', 'not'),
            ('يَلِدْ', 'Yalid', 'He begets'),
            ('وَلَمْ', 'Wa lam', 'and not'),
            ('يُولَدْ', 'Yoolad', 'He is begotten'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_ikhlas_3.mp3',
        ),
        SurahLessonLine(
          id: 'ikhlas_4',
          arabic: 'وَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ',
          transliteration: 'Wa lam yakul-lahu kufuwan ahad',
          translation: 'And there is none comparable to Him.',
          words: _words('ikhlas_4', 'al_ikhlas', const [
            ('وَلَمْ', 'Wa lam', 'and not'),
            ('يَكُن', 'Yakun', 'is'),
            ('لَّهُ', 'Lahu', 'for Him'),
            ('كُفُوًا', 'Kufuwan', 'comparable'),
            ('أَحَدٌ', 'Ahad', 'anyone'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_ikhlas_4.mp3',
        ),
      ],
    ),
    SurahLesson(
      id: 'al_falaq',
      name: 'Al-Falaq',
      lines: [
        SurahLessonLine(
          id: 'falaq_1',
          arabic: 'قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ',
          transliteration: 'Qul a\'oodhu birabbil falaq',
          translation: 'Say: I seek refuge in the Lord of daybreak.',
          words: _words('falaq_1', 'al_falaq', const [
            ('قُلْ', 'Qul', 'Say'),
            ('أَعُوذُ', 'A\'oodhu', 'I seek refuge'),
            ('بِرَبِّ', 'Birabbi', 'in the Lord of'),
            ('الْفَلَقِ', 'Al-falaq', 'daybreak'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_falaq_1.mp3',
        ),
        SurahLessonLine(
          id: 'falaq_2',
          arabic: 'مِن شَرِّ مَا خَلَقَ',
          transliteration: 'Min sharri ma khalaq',
          translation: 'From the evil of that which He created.',
          words: _words('falaq_2', 'al_falaq', const [
            ('مِن', 'Min', 'From'),
            ('شَرِّ', 'Sharri', 'the evil of'),
            ('مَا', 'Ma', 'that which'),
            ('خَلَقَ', 'Khalaq', 'He created'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_falaq_2.mp3',
        ),
        SurahLessonLine(
          id: 'falaq_3',
          arabic: 'وَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ',
          transliteration: 'Wa min sharri ghasiqin idha waqab',
          translation: 'And from the evil of darkness when it settles.',
          words: _words('falaq_3', 'al_falaq', const [
            ('وَمِن', 'Wa min', 'And from'),
            ('شَرِّ', 'Sharri', 'the evil of'),
            ('غَاسِقٍ', 'Ghasiqin', 'darkness'),
            ('إِذَا', 'Idha', 'when'),
            ('وَقَبَ', 'Waqab', 'it settles'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_falaq_3.mp3',
        ),
        SurahLessonLine(
          id: 'falaq_4',
          arabic: 'وَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ',
          transliteration: 'Wa min sharri an-naffathati fil \'uqad',
          translation: 'And from the evil of the blowers [of evil] in knots.',
          words: _words('falaq_4', 'al_falaq', const [
            ('وَمِن', 'Wa min', 'And from'),
            ('شَرِّ', 'Sharri', 'the evil of'),
            ('النَّفَّاثَاتِ', 'An-naffathati', 'the blowers'),
            ('فِي', 'Fi', 'in'),
            ('الْعُقَدِ', 'Al-\'uqad', 'the knots'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_falaq_4.mp3',
        ),
        SurahLessonLine(
          id: 'falaq_5',
          arabic: 'وَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ',
          transliteration: 'Wa min sharri hasidin idha hasad',
          translation: 'And from the evil of an envier when he envies.',
          words: _words('falaq_5', 'al_falaq', const [
            ('وَمِن', 'Wa min', 'And from'),
            ('شَرِّ', 'Sharri', 'the evil of'),
            ('حَاسِدٍ', 'Hasidin', 'an envier'),
            ('إِذَا', 'Idha', 'when'),
            ('حَسَدَ', 'Hasad', 'he envies'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_falaq_5.mp3',
        ),
      ],
    ),
    SurahLesson(
      id: 'an_nas',
      name: 'An-Nas',
      lines: [
        SurahLessonLine(
          id: 'nas_1',
          arabic: 'قُلْ أَعُوذُ بِرَبِّ النَّاسِ',
          transliteration: 'Qul a\'oodhu birabbin-nas',
          translation: 'Say: I seek refuge in the Lord of mankind.',
          words: _words('nas_1', 'an_nas', const [
            ('قُلْ', 'Qul', 'Say'),
            ('أَعُوذُ', 'A\'oodhu', 'I seek refuge'),
            ('بِرَبِّ', 'Birabbi', 'in the Lord of'),
            ('النَّاسِ', 'An-nas', 'mankind'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/an_nas_1.mp3',
        ),
        SurahLessonLine(
          id: 'nas_2',
          arabic: 'مَلِكِ النَّاسِ',
          transliteration: 'Malikin-nas',
          translation: 'The King of mankind.',
          words: _words('nas_2', 'an_nas', const [
            ('مَلِكِ', 'Maliki', 'The King of'),
            ('النَّاسِ', 'An-nas', 'mankind'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/an_nas_2.mp3',
        ),
        SurahLessonLine(
          id: 'nas_3',
          arabic: 'إِلٰهِ النَّاسِ',
          transliteration: 'Ilahin-nas',
          translation: 'The God of mankind.',
          words: _words('nas_3', 'an_nas', const [
            ('إِلٰهِ', 'Ilahi', 'The God of'),
            ('النَّاسِ', 'An-nas', 'mankind'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/an_nas_3.mp3',
        ),
        SurahLessonLine(
          id: 'nas_4',
          arabic: 'مِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ',
          transliteration: 'Min sharril-waswasil khannas',
          translation: 'From the evil of the whispering slinking [Satan].',
          words: _words('nas_4', 'an_nas', const [
            ('مِن', 'Min', 'From'),
            ('شَرِّ', 'Sharri', 'the evil of'),
            ('الْوَسْوَاسِ', 'Al-waswasi', 'the whisperer'),
            ('الْخَنَّاسِ', 'Al-khannas', 'the slinking one'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/an_nas_4.mp3',
        ),
        SurahLessonLine(
          id: 'nas_5',
          arabic: 'الَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ',
          transliteration: 'Alladhi yuwaswisu fi sudoorin-nas',
          translation: 'Who whispers in the breasts of mankind.',
          words: _words('nas_5', 'an_nas', const [
            ('الَّذِي', 'Alladhi', 'Who'),
            ('يُوَسْوِسُ', 'Yuwaswisu', 'whispers'),
            ('فِي', 'Fi', 'in'),
            ('صُدُورِ', 'Sudoori', 'the breasts of'),
            ('النَّاسِ', 'An-nas', 'mankind'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/an_nas_5.mp3',
        ),
        SurahLessonLine(
          id: 'nas_6',
          arabic: 'مِنَ الْجِنَّةِ وَالنَّاسِ',
          transliteration: 'Minal jinnati wan-nas',
          translation: 'From among the jinn and mankind.',
          words: _words('nas_6', 'an_nas', const [
            ('مِنَ', 'Mina', 'From among'),
            ('الْجِنَّةِ', 'Al-jinnati', 'the jinn'),
            ('وَالنَّاسِ', 'Wan-nas', 'and mankind'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/an_nas_6.mp3',
        ),
      ],
    ),
    SurahLesson(
      id: 'al_kawthar',
      name: 'Al-Kawthar',
      lines: [
        SurahLessonLine(
          id: 'kawthar_1',
          arabic: 'إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ',
          transliteration: 'Inna a\'taynaka al-kawthar',
          translation: 'Indeed, We have granted you al-Kawthar.',
          words: _words('kawthar_1', 'al_kawthar', const [
            ('إِنَّا', 'Inna', 'Indeed, We'),
            ('أَعْطَيْنَاكَ', 'A\'taynaka', 'have granted you'),
            ('الْكَوْثَرَ', 'Al-kawthar', 'al-Kawthar'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_kawthar_1.mp3',
        ),
        SurahLessonLine(
          id: 'kawthar_2',
          arabic: 'فَصَلِّ لِرَبِّكَ وَانْحَرْ',
          transliteration: 'Fasalli lirabbika wanhar',
          translation: 'So pray to your Lord and sacrifice.',
          words: _words('kawthar_2', 'al_kawthar', const [
            ('فَصَلِّ', 'Fasalli', 'So pray'),
            ('لِرَبِّكَ', 'Lirabbika', 'to your Lord'),
            ('وَانْحَرْ', 'Wanhar', 'and sacrifice'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_kawthar_2.mp3',
        ),
        SurahLessonLine(
          id: 'kawthar_3',
          arabic: 'إِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ',
          transliteration: 'Inna shani\'aka huwa al-abtar',
          translation: 'Indeed, your enemy is the one cut off.',
          words: _words('kawthar_3', 'al_kawthar', const [
            ('إِنَّ', 'Inna', 'Indeed'),
            ('شَانِئَكَ', 'Shani\'aka', 'your enemy'),
            ('هُوَ', 'Huwa', 'he is'),
            ('الْأَبْتَرُ', 'Al-abtar', 'the one cut off'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_kawthar_3.mp3',
        ),
      ],
    ),
    SurahLesson(
      id: 'al_asr',
      name: 'Al-Asr',
      lines: [
        SurahLessonLine(
          id: 'asr_1',
          arabic: 'وَالْعَصْرِ',
          transliteration: 'Wal-\'asr',
          translation: 'By time,',
          words: _words('asr_1', 'al_asr', const [
            ('وَالْعَصْرِ', 'Wal-\'asr', 'By time'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_asr_1.mp3',
        ),
        SurahLessonLine(
          id: 'asr_2',
          arabic: 'إِنَّ الْإِنسَانَ لَفِي خُسْرٍ',
          transliteration: 'Inna al-insana lafee khusr',
          translation: 'Indeed, mankind is in loss,',
          words: _words('asr_2', 'al_asr', const [
            ('إِنَّ', 'Inna', 'Indeed'),
            ('الْإِنسَانَ', 'Al-insana', 'mankind'),
            ('لَفِي', 'Lafee', 'is in'),
            ('خُسْرٍ', 'Khusr', 'loss'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_asr_2.mp3',
        ),
        SurahLessonLine(
          id: 'asr_3',
          arabic: 'إِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ',
          transliteration: 'Illa alladheena amanu wa \'amilu as-salihati wa tawasaw bil-haqqi wa tawasaw bis-sabr',
          translation:
              'Except for those who have believed and done righteous deeds and advised each other to truth and advised each other to patience.',
          words: _words('asr_3', 'al_asr', const [
            ('إِلَّا', 'Illa', 'Except for'),
            ('الَّذِينَ', 'Alladheena', 'those who'),
            ('آمَنُوا', 'Amanu', 'have believed'),
            ('وَعَمِلُوا', 'Wa \'amilu', 'and done'),
            ('الصَّالِحَاتِ', 'As-salihati', 'righteous deeds'),
            ('وَتَوَاصَوْا', 'Wa tawasaw', 'and advised each other'),
            ('بِالْحَقِّ', 'Bil-haqqi', 'to truth'),
            ('وَتَوَاصَوْا', 'Wa tawasaw', 'and advised each other'),
            ('بِالصَّبْرِ', 'Bis-sabr', 'to patience'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/al_asr_3.mp3',
        ),
      ],
    ),
    SurahLesson(
      id: 'an_nasr',
      name: 'An-Nasr',
      lines: [
        SurahLessonLine(
          id: 'nasr_1',
          arabic: 'إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ',
          transliteration: 'Idha ja\'a nasrullahi wal-fath',
          translation: 'When the victory of Allah has come and the conquest,',
          words: _words('nasr_1', 'an_nasr', const [
            ('إِذَا', 'Idha', 'When'),
            ('جَاءَ', 'Ja\'a', 'has come'),
            ('نَصْرُ', 'Nasru', 'the victory of'),
            ('اللَّهِ', 'Allahi', 'Allah'),
            ('وَالْفَتْحُ', 'Wal-fath', 'and the conquest'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/an_nasr_1.mp3',
        ),
        SurahLessonLine(
          id: 'nasr_2',
          arabic: 'وَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا',
          transliteration: 'Wa ra\'ayta an-nasa yadkhuloona fee deenillahi afwaja',
          translation: 'And you see the people entering into the religion of Allah in multitudes,',
          words: _words('nasr_2', 'an_nasr', const [
            ('وَرَأَيْتَ', 'Wa ra\'ayta', 'And you see'),
            ('النَّاسَ', 'An-nasa', 'the people'),
            ('يَدْخُلُونَ', 'Yadkhuloona', 'entering'),
            ('فِي', 'Fee', 'into'),
            ('دِينِ', 'Deeni', 'the religion of'),
            ('اللَّهِ', 'Allahi', 'Allah'),
            ('أَفْوَاجًا', 'Afwaja', 'in multitudes'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/an_nasr_2.mp3',
        ),
        SurahLessonLine(
          id: 'nasr_3',
          arabic: 'فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا',
          transliteration: 'Fasabbih bihamdi rabbika wastaghfirhu, innahu kana tawwaba',
          translation: 'Then exalt Him with praise of your Lord and ask forgiveness of Him. Indeed, He is ever Accepting of repentance.',
          words: _words('nasr_3', 'an_nasr', const [
            ('فَسَبِّحْ', 'Fasabbih', 'Then exalt Him'),
            ('بِحَمْدِ', 'Bihamdi', 'with praise of'),
            ('رَبِّكَ', 'Rabbika', 'your Lord'),
            ('وَاسْتَغْفِرْهُ', 'Wastaghfirhu', 'and ask forgiveness of Him'),
            ('إِنَّهُ', 'Innahu', 'Indeed, He'),
            ('كَانَ', 'Kana', 'is ever'),
            ('تَوَّابًا', 'Tawwaba', 'Accepting of repentance'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/an_nasr_3.mp3',
        ),
      ],
    ),
    SurahLesson(
      id: 'quraysh',
      name: 'Quraysh',
      lines: [
        SurahLessonLine(
          id: 'quraysh_1',
          arabic: 'لِإِيلَافِ قُرَيْشٍ',
          transliteration: 'Li\'eelafi Quraysh',
          translation: 'For the accustomed security of the Quraysh,',
          words: _words('quraysh_1', 'quraysh', const [
            ('لِإِيلَافِ', 'Li\'eelafi', 'For the accustomed security of'),
            ('قُرَيْشٍ', 'Quraysh', 'the Quraysh'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/quraysh_1.mp3',
        ),
        SurahLessonLine(
          id: 'quraysh_2',
          arabic: 'إِيلَافِهِمْ رِحْلَةَ الشِّتَاءِ وَالصَّيْفِ',
          transliteration: 'Eelafihim rihlata ash-shita\'i was-sayf',
          translation: 'Their accustomed security in the caravan of winter and summer,',
          words: _words('quraysh_2', 'quraysh', const [
            ('إِيلَافِهِمْ', 'Eelafihim', 'Their accustomed security'),
            ('رِحْلَةَ', 'Rihlata', 'in the caravan of'),
            ('الشِّتَاءِ', 'Ash-shita\'i', 'winter'),
            ('وَالصَّيْفِ', 'Was-sayf', 'and summer'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/quraysh_2.mp3',
        ),
        SurahLessonLine(
          id: 'quraysh_3',
          arabic: 'فَلْيَعْبُدُوا رَبَّ هَٰذَا الْبَيْتِ',
          transliteration: 'Falya\'budoo rabba hadha al-bayt',
          translation: 'Let them worship the Lord of this House,',
          words: _words('quraysh_3', 'quraysh', const [
            ('فَلْيَعْبُدُوا', 'Falya\'budoo', 'Let them worship'),
            ('رَبَّ', 'Rabba', 'the Lord of'),
            ('هَٰذَا', 'Hadha', 'this'),
            ('الْبَيْتِ', 'Al-bayt', 'House'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/quraysh_3.mp3',
        ),
        SurahLessonLine(
          id: 'quraysh_4',
          arabic: 'الَّذِي أَطْعَمَهُم مِّن جُوعٍ وَآمَنَهُم مِّنْ خَوْفٍ',
          transliteration: 'Alladhi at\'amahum min ju\'in wa amanahum min khawf',
          translation: 'Who has fed them, [saving them] from hunger and made them safe from fear.',
          words: _words('quraysh_4', 'quraysh', const [
            ('الَّذِي', 'Alladhi', 'Who'),
            ('أَطْعَمَهُم', 'At\'amahum', 'has fed them'),
            ('مِّن', 'Min', 'from'),
            ('جُوعٍ', 'Ju\'in', 'hunger'),
            ('وَآمَنَهُم', 'Wa amanahum', 'and made them safe'),
            ('مِّنْ', 'Min', 'from'),
            ('خَوْفٍ', 'Khawf', 'fear'),
          ]),
          audioAssetPath: 'assets/audio/learn_quran/surahs/quraysh_4.mp3',
        ),
      ],
    ),
  ];
}
