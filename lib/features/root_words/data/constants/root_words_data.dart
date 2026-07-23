import '../../domain/entities/root_word.dart';

/// A curated set of common Quranic Arabic roots, their derived words, and a
/// sample of where those words occur — bundled as static reference data.
const List<RootWord> kRootWordsData = [
  RootWord(
    id: 'rhm',
    rootArabic: 'ر ح م',
    rootTransliteration: 'R-H-M',
    coreMeaning: 'Mercy, compassion, womb-kinship',
    derivedWords: [
      DerivedWord(arabic: 'رَحْمَة', transliteration: 'Rahmah', meaning: 'Mercy'),
      DerivedWord(arabic: 'الرَّحْمَنُ', transliteration: 'Ar-Rahman', meaning: 'The Most Compassionate'),
      DerivedWord(arabic: 'الرَّحِيمُ', transliteration: 'Ar-Raheem', meaning: 'The Most Merciful'),
      DerivedWord(arabic: 'رَحِمَ', transliteration: 'Rahima', meaning: 'He had mercy'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 1, surahNameEnglish: 'Al-Faatiha', ayahNumberInSurah: 1, arabicWord: 'الرَّحْمَنِ الرَّحِيمِ'),
      RootWordVerseRef(surahNumber: 6, surahNameEnglish: "Al-An'aam", ayahNumberInSurah: 54, arabicWord: 'الرَّحْمَةَ'),
      RootWordVerseRef(surahNumber: 21, surahNameEnglish: 'Al-Anbiyaa', ayahNumberInSurah: 107, arabicWord: 'رَحْمَةً'),
    ],
  ),
  RootWord(
    id: 'ilm',
    rootArabic: 'ع ل م',
    rootTransliteration: "'-L-M",
    coreMeaning: 'Knowledge, knowing',
    derivedWords: [
      DerivedWord(arabic: 'عِلْم', transliteration: 'Ilm', meaning: 'Knowledge'),
      DerivedWord(arabic: 'الْعَلِيمُ', transliteration: 'Al-Alim', meaning: 'The All-Knowing'),
      DerivedWord(arabic: 'عَالِم', transliteration: 'Aalim', meaning: 'A knowledgeable person'),
      DerivedWord(arabic: 'يَعْلَمُ', transliteration: "Ya'lamu", meaning: 'He knows'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 96, surahNameEnglish: 'Al-Alaq', ayahNumberInSurah: 5, arabicWord: 'يَعْلَمْ'),
      RootWordVerseRef(surahNumber: 58, surahNameEnglish: 'Al-Mujaadila', ayahNumberInSurah: 11, arabicWord: 'الْعِلْمَ'),
      RootWordVerseRef(surahNumber: 20, surahNameEnglish: 'Taa-Haa', ayahNumberInSurah: 114, arabicWord: 'عِلْمًا'),
    ],
  ),
  RootWord(
    id: 'sbr',
    rootArabic: 'ص ب ر',
    rootTransliteration: 'S-B-R',
    coreMeaning: 'Patience, perseverance, restraint',
    derivedWords: [
      DerivedWord(arabic: 'صَبْر', transliteration: 'Sabr', meaning: 'Patience'),
      DerivedWord(arabic: 'الصَّابِرِينَ', transliteration: 'As-Sabireen', meaning: 'The patient ones'),
      DerivedWord(arabic: 'اصْبِرْ', transliteration: 'Isbir', meaning: 'Be patient!'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 153, arabicWord: 'الصَّابِرِينَ'),
      RootWordVerseRef(surahNumber: 3, surahNameEnglish: 'Aal-i-Imraan', ayahNumberInSurah: 200, arabicWord: 'اصْبِرُوا'),
      RootWordVerseRef(surahNumber: 39, surahNameEnglish: 'Az-Zumar', ayahNumberInSurah: 10, arabicWord: 'الصَّابِرُونَ'),
    ],
  ),
  RootWord(
    id: 'hmd',
    rootArabic: 'ح م د',
    rootTransliteration: 'H-M-D',
    coreMeaning: 'Praise, gratitude',
    derivedWords: [
      DerivedWord(arabic: 'حَمْد', transliteration: 'Hamd', meaning: 'Praise'),
      DerivedWord(arabic: 'الْحَمِيدُ', transliteration: 'Al-Hamid', meaning: 'The Praiseworthy'),
      DerivedWord(arabic: 'مُحَمَّد', transliteration: 'Muhammad', meaning: 'The praised one'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 1, surahNameEnglish: 'Al-Faatiha', ayahNumberInSurah: 2, arabicWord: 'الْحَمْدُ'),
      RootWordVerseRef(surahNumber: 14, surahNameEnglish: 'Ibrahim', ayahNumberInSurah: 1, arabicWord: 'حَمِيدٍ'),
    ],
  ),
  RootWord(
    id: 'slm',
    rootArabic: 'س ل م',
    rootTransliteration: 'S-L-M',
    coreMeaning: 'Peace, safety, submission',
    derivedWords: [
      DerivedWord(arabic: 'سَلَام', transliteration: 'Salam', meaning: 'Peace'),
      DerivedWord(arabic: 'إِسْلَام', transliteration: 'Islam', meaning: 'Submission to Allah'),
      DerivedWord(arabic: 'مُسْلِم', transliteration: 'Muslim', meaning: 'One who submits'),
      DerivedWord(arabic: 'السَّلَامُ', transliteration: 'As-Salam', meaning: 'The Source of Peace'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 3, surahNameEnglish: 'Aal-i-Imraan', ayahNumberInSurah: 19, arabicWord: 'الْإِسْلَامُ'),
      RootWordVerseRef(surahNumber: 6, surahNameEnglish: "Al-An'aam", ayahNumberInSurah: 54, arabicWord: 'سَلَامٌ'),
    ],
  ),
  RootWord(
    id: 'ktb',
    rootArabic: 'ك ت ب',
    rootTransliteration: 'K-T-B',
    coreMeaning: 'Writing, prescribing, decreeing',
    derivedWords: [
      DerivedWord(arabic: 'كِتَاب', transliteration: 'Kitab', meaning: 'Book'),
      DerivedWord(arabic: 'كَتَبَ', transliteration: 'Kataba', meaning: 'He wrote / decreed'),
      DerivedWord(arabic: 'مَكْتُوب', transliteration: 'Maktub', meaning: 'Written / decreed'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 2, arabicWord: 'الْكِتَابُ'),
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 183, arabicWord: 'كُتِبَ'),
    ],
  ),
  RootWord(
    id: 'qwl',
    rootArabic: 'ق و ل',
    rootTransliteration: 'Q-W-L',
    coreMeaning: 'Speech, saying',
    derivedWords: [
      DerivedWord(arabic: 'قَوْل', transliteration: 'Qawl', meaning: 'A saying / speech'),
      DerivedWord(arabic: 'قَالَ', transliteration: 'Qala', meaning: 'He said'),
      DerivedWord(arabic: 'قُلْ', transliteration: 'Qul', meaning: 'Say!'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 112, surahNameEnglish: 'Al-Ikhlaas', ayahNumberInSurah: 1, arabicWord: 'قُلْ'),
      RootWordVerseRef(surahNumber: 33, surahNameEnglish: 'Al-Ahzaab', ayahNumberInSurah: 70, arabicWord: 'قَوْلًا'),
    ],
  ),
  RootWord(
    id: 'abd',
    rootArabic: 'ع ب د',
    rootTransliteration: "'-B-D",
    coreMeaning: 'Worship, servitude',
    derivedWords: [
      DerivedWord(arabic: 'عِبَادَة', transliteration: 'Ibadah', meaning: 'Worship'),
      DerivedWord(arabic: 'عَبْد', transliteration: 'Abd', meaning: 'A servant/slave (of Allah)'),
      DerivedWord(arabic: 'نَعْبُدُ', transliteration: "Na'budu", meaning: 'We worship'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 1, surahNameEnglish: 'Al-Faatiha', ayahNumberInSurah: 5, arabicWord: 'نَعْبُدُ'),
      RootWordVerseRef(surahNumber: 51, surahNameEnglish: 'Adh-Dhaariyat', ayahNumberInSurah: 56, arabicWord: 'لِيَعْبُدُونِ'),
    ],
  ),
  RootWord(
    id: 'hdy',
    rootArabic: 'ه د ي',
    rootTransliteration: 'H-D-Y',
    coreMeaning: 'Guidance',
    derivedWords: [
      DerivedWord(arabic: 'هُدَى', transliteration: 'Huda', meaning: 'Guidance'),
      DerivedWord(arabic: 'الْهَادِي', transliteration: 'Al-Hadi', meaning: 'The Guide'),
      DerivedWord(arabic: 'اهْدِنَا', transliteration: "Ihdina", meaning: 'Guide us'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 1, surahNameEnglish: 'Al-Faatiha', ayahNumberInSurah: 6, arabicWord: 'اهْدِنَا'),
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 2, arabicWord: 'هُدًى'),
    ],
  ),
  RootWord(
    id: 'khlq',
    rootArabic: 'خ ل ق',
    rootTransliteration: 'Kh-L-Q',
    coreMeaning: 'Creation, creating',
    derivedWords: [
      DerivedWord(arabic: 'خَلْق', transliteration: 'Khalq', meaning: 'Creation'),
      DerivedWord(arabic: 'الْخَالِقُ', transliteration: 'Al-Khaliq', meaning: 'The Creator'),
      DerivedWord(arabic: 'خَلَقَ', transliteration: 'Khalaqa', meaning: 'He created'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 96, surahNameEnglish: 'Al-Alaq', ayahNumberInSurah: 1, arabicWord: 'خَلَقَ'),
      RootWordVerseRef(surahNumber: 23, surahNameEnglish: 'Al-Muminoon', ayahNumberInSurah: 14, arabicWord: 'الْخَالِقِينَ'),
    ],
  ),
  RootWord(
    id: 'qdr',
    rootArabic: 'ق د ر',
    rootTransliteration: 'Q-D-R',
    coreMeaning: 'Measure, decree, power',
    derivedWords: [
      DerivedWord(arabic: 'قَدَر', transliteration: 'Qadar', meaning: 'Divine decree'),
      DerivedWord(arabic: 'الْمُقْتَدِرُ', transliteration: 'Al-Muqtadir', meaning: 'The All-Powerful'),
      DerivedWord(arabic: 'قَدِير', transliteration: 'Qadeer', meaning: 'All-Capable'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 97, surahNameEnglish: 'Al-Qadr', ayahNumberInSurah: 1, arabicWord: 'الْقَدْرِ'),
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 20, arabicWord: 'قَدِيرٌ'),
    ],
  ),
  RootWord(
    id: 'rzq',
    rootArabic: 'ر ز ق',
    rootTransliteration: 'R-Z-Q',
    coreMeaning: 'Provision, sustenance',
    derivedWords: [
      DerivedWord(arabic: 'رِزْق', transliteration: 'Rizq', meaning: 'Provision'),
      DerivedWord(arabic: 'الرَّزَّاقُ', transliteration: 'Ar-Razzaq', meaning: 'The Provider'),
      DerivedWord(arabic: 'يَرْزُقُ', transliteration: 'Yarzuqu', meaning: 'He provides'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 3, arabicWord: 'رَزَقْنَاهُمْ'),
      RootWordVerseRef(surahNumber: 51, surahNameEnglish: 'Adh-Dhaariyat', ayahNumberInSurah: 58, arabicWord: 'الرَّزَّاقُ'),
    ],
  ),
  RootWord(
    id: 'nwr',
    rootArabic: 'ن و ر',
    rootTransliteration: 'N-W-R',
    coreMeaning: 'Light',
    derivedWords: [
      DerivedWord(arabic: 'نُور', transliteration: 'Nur', meaning: 'Light'),
      DerivedWord(arabic: 'النُّورُ', transliteration: 'An-Nur', meaning: 'The Light'),
      DerivedWord(arabic: 'يُنِيرُ', transliteration: 'Yunir', meaning: 'It illuminates'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 24, surahNameEnglish: 'An-Noor', ayahNumberInSurah: 35, arabicWord: 'نُورُ'),
      RootWordVerseRef(surahNumber: 5, surahNameEnglish: 'Al-Maaida', ayahNumberInSurah: 15, arabicWord: 'نُورٌ'),
    ],
  ),
  RootWord(
    id: 'jnn',
    rootArabic: 'ج ن ن',
    rootTransliteration: 'J-N-N',
    coreMeaning: 'Concealment, garden (shaded/hidden ground)',
    derivedWords: [
      DerivedWord(arabic: 'جَنَّة', transliteration: 'Jannah', meaning: 'Garden / Paradise'),
      DerivedWord(arabic: 'جِنّ', transliteration: 'Jinn', meaning: 'The unseen beings'),
      DerivedWord(arabic: 'جَنَّات', transliteration: 'Jannat', meaning: 'Gardens'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 25, arabicWord: 'جَنَّاتٍ'),
      RootWordVerseRef(surahNumber: 55, surahNameEnglish: 'Ar-Rahman', ayahNumberInSurah: 46, arabicWord: 'جَنَّتَانِ'),
    ],
  ),
  RootWord(
    id: 'nzl',
    rootArabic: 'ن ز ل',
    rootTransliteration: 'N-Z-L',
    coreMeaning: 'Descending, sending down (revelation)',
    derivedWords: [
      DerivedWord(arabic: 'تَنْزِيل', transliteration: 'Tanzil', meaning: 'A revelation sent down'),
      DerivedWord(arabic: 'أَنْزَلَ', transliteration: 'Anzala', meaning: 'He sent down'),
      DerivedWord(arabic: 'نَزَّلَ', transliteration: 'Nazzala', meaning: 'He sent down (gradually)'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 4, arabicWord: 'أُنْزِلَ'),
      RootWordVerseRef(surahNumber: 97, surahNameEnglish: 'Al-Qadr', ayahNumberInSurah: 1, arabicWord: 'أَنْزَلْنَاهُ'),
    ],
  ),
  RootWord(
    id: 'amn',
    rootArabic: 'ء م ن',
    rootTransliteration: "'-M-N",
    coreMeaning: 'Safety, trust, belief',
    derivedWords: [
      DerivedWord(arabic: 'إِيمَان', transliteration: 'Iman', meaning: 'Faith / belief'),
      DerivedWord(arabic: 'الْمُؤْمِنُ', transliteration: 'Al-Mumin', meaning: 'The Giver of Faith'),
      DerivedWord(arabic: 'آمَنُوا', transliteration: 'Amanu', meaning: 'They believed'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 3, arabicWord: 'يُؤْمِنُونَ'),
      RootWordVerseRef(surahNumber: 8, surahNameEnglish: 'Al-Anfaal', ayahNumberInSurah: 2, arabicWord: 'الْمُؤْمِنُونَ'),
    ],
  ),
  RootWord(
    id: 'hqq',
    rootArabic: 'ح ق ق',
    rootTransliteration: 'H-Q-Q',
    coreMeaning: 'Truth, right, reality',
    derivedWords: [
      DerivedWord(arabic: 'حَقّ', transliteration: 'Haqq', meaning: 'Truth / right'),
      DerivedWord(arabic: 'الْحَقُّ', transliteration: 'Al-Haqq', meaning: 'The Absolute Truth'),
      DerivedWord(arabic: 'حَقِيقَة', transliteration: 'Haqiqah', meaning: 'Reality'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 42, arabicWord: 'الْحَقَّ'),
      RootWordVerseRef(surahNumber: 22, surahNameEnglish: 'Al-Hajj', ayahNumberInSurah: 62, arabicWord: 'الْحَقُّ'),
    ],
  ),
  RootWord(
    id: 'ghfr',
    rootArabic: 'غ ف ر',
    rootTransliteration: 'Gh-F-R',
    coreMeaning: 'Forgiveness, covering (sin)',
    derivedWords: [
      DerivedWord(arabic: 'مَغْفِرَة', transliteration: 'Maghfirah', meaning: 'Forgiveness'),
      DerivedWord(arabic: 'الْغَفُورُ', transliteration: 'Al-Ghafur', meaning: 'The Great Forgiver'),
      DerivedWord(arabic: 'اسْتَغْفَرَ', transliteration: 'Istaghfara', meaning: 'He sought forgiveness'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 39, surahNameEnglish: 'Az-Zumar', ayahNumberInSurah: 53, arabicWord: 'يَغْفِرُ'),
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 199, arabicWord: 'اسْتَغْفِرُوا'),
    ],
  ),
  RootWord(
    id: 'dhkr',
    rootArabic: 'ذ ك ر',
    rootTransliteration: 'Dh-K-R',
    coreMeaning: 'Remembrance, mention',
    derivedWords: [
      DerivedWord(arabic: 'ذِكْر', transliteration: 'Dhikr', meaning: 'Remembrance'),
      DerivedWord(arabic: 'اذْكُرُوا', transliteration: "Udhkuru", meaning: 'Remember!'),
      DerivedWord(arabic: 'تَذَكَّرَ', transliteration: 'Tadhakkara', meaning: 'He reflected / remembered'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 152, arabicWord: 'اذْكُرُونِي'),
      RootWordVerseRef(surahNumber: 13, surahNameEnglish: "Ar-Ra'd", ayahNumberInSurah: 28, arabicWord: 'ذِكْرِ'),
    ],
  ),
  RootWord(
    id: 'shkr',
    rootArabic: 'ش ك ر',
    rootTransliteration: 'Sh-K-R',
    coreMeaning: 'Gratitude, thankfulness',
    derivedWords: [
      DerivedWord(arabic: 'شُكْر', transliteration: 'Shukr', meaning: 'Gratitude'),
      DerivedWord(arabic: 'الشَّكُورُ', transliteration: 'Ash-Shakur', meaning: 'The Most Appreciative'),
      DerivedWord(arabic: 'اشْكُرُوا', transliteration: 'Ushkuru', meaning: 'Be grateful!'),
    ],
    occurrences: [
      RootWordVerseRef(surahNumber: 2, surahNameEnglish: 'Al-Baqara', ayahNumberInSurah: 152, arabicWord: 'اشْكُرُوا'),
      RootWordVerseRef(surahNumber: 14, surahNameEnglish: 'Ibrahim', ayahNumberInSurah: 7, arabicWord: 'شَكَرْتُمْ'),
    ],
  ),
];
