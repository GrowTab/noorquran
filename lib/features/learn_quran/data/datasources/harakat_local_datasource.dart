import '../../domain/entities/harakat_mark.dart';

/// Static seed data for the 9 harakat (diacritics) covered by Module 3.
abstract class HarakatLocalDataSource {
  List<HarakatMark> getAllHarakat();
}

class HarakatLocalDataSourceImpl implements HarakatLocalDataSource {
  const HarakatLocalDataSourceImpl();

  @override
  List<HarakatMark> getAllHarakat() => _harakat;

  static const List<HarakatMark> _harakat = [
    HarakatMark(
      id: 'fatha',
      symbol: 'َ',
      name: 'Fatha',
      soundDescription: 'A short "a" sound, produced with the mouth slightly open.',
      audioAssetPath: 'assets/audio/learn_quran/harakat/fatha.mp3',
      exampleLetterCombination: 'بَ',
      exampleWordArabic: 'بَابٌ',
      exampleWordTransliteration: 'Bab',
      exampleWordTranslation: 'Door',
    ),
    HarakatMark(
      id: 'kasra',
      symbol: 'ِ',
      name: 'Kasra',
      soundDescription: 'A short "i" sound, produced with the mouth relaxed and slightly spread.',
      audioAssetPath: 'assets/audio/learn_quran/harakat/kasra.mp3',
      exampleLetterCombination: 'بِ',
      exampleWordArabic: 'بِنْتٌ',
      exampleWordTransliteration: 'Bint',
      exampleWordTranslation: 'Girl',
    ),
    HarakatMark(
      id: 'damma',
      symbol: 'ُ',
      name: 'Damma',
      soundDescription: 'A short "u" sound, produced with the lips rounded.',
      audioAssetPath: 'assets/audio/learn_quran/harakat/damma.mp3',
      exampleLetterCombination: 'بُ',
      exampleWordArabic: 'بُسْتَانٌ',
      exampleWordTransliteration: 'Bustan',
      exampleWordTranslation: 'Garden',
    ),
    HarakatMark(
      id: 'tanween_fath',
      symbol: 'ً',
      name: 'Tanween Fath',
      soundDescription: 'An "an" sound at the end of a word — a doubled Fatha with a nasal "n" tail.',
      audioAssetPath: 'assets/audio/learn_quran/harakat/tanween_fath.mp3',
      exampleLetterCombination: 'بًا',
      exampleWordArabic: 'كِتَابًا',
      exampleWordTransliteration: 'Kitaban',
      exampleWordTranslation: 'A book (obj.)',
    ),
    HarakatMark(
      id: 'tanween_kasr',
      symbol: 'ٍ',
      name: 'Tanween Kasr',
      soundDescription: 'An "in" sound at the end of a word — a doubled Kasra with a nasal "n" tail.',
      audioAssetPath: 'assets/audio/learn_quran/harakat/tanween_kasr.mp3',
      exampleLetterCombination: 'بٍ',
      exampleWordArabic: 'كِتَابٍ',
      exampleWordTransliteration: 'Kitabin',
      exampleWordTranslation: 'Of a book',
    ),
    HarakatMark(
      id: 'tanween_damm',
      symbol: 'ٌ',
      name: 'Tanween Damm',
      soundDescription: 'An "un" sound at the end of a word — a doubled Damma with a nasal "n" tail.',
      audioAssetPath: 'assets/audio/learn_quran/harakat/tanween_damm.mp3',
      exampleLetterCombination: 'بٌ',
      exampleWordArabic: 'كِتَابٌ',
      exampleWordTransliteration: 'Kitabun',
      exampleWordTranslation: 'A book',
    ),
    HarakatMark(
      id: 'sukoon',
      symbol: 'ْ',
      name: 'Sukoon',
      soundDescription: 'No vowel sound at all — the letter is pronounced with a hard stop, no vowel added.',
      audioAssetPath: 'assets/audio/learn_quran/harakat/sukoon.mp3',
      exampleLetterCombination: 'بْ',
      exampleWordArabic: 'يَكْتُبْ',
      exampleWordTransliteration: 'Yaktub',
      exampleWordTranslation: 'He writes',
    ),
    HarakatMark(
      id: 'shaddah',
      symbol: 'ّ',
      name: 'Shaddah',
      soundDescription: 'Doubles the letter it sits on, holding and emphasizing its sound.',
      audioAssetPath: 'assets/audio/learn_quran/harakat/shaddah.mp3',
      exampleLetterCombination: 'بّ',
      exampleWordArabic: 'مُحَمَّدٌ',
      exampleWordTransliteration: 'Muhammad',
      exampleWordTranslation: '(a name)',
    ),
    HarakatMark(
      id: 'madd',
      symbol: 'ٰ',
      name: 'Madd',
      soundDescription: 'An elongation mark — stretches the vowel sound for roughly two extra counts.',
      audioAssetPath: 'assets/audio/learn_quran/harakat/madd.mp3',
      exampleLetterCombination: 'بَا',
      exampleWordArabic: 'قَالَ',
      exampleWordTransliteration: 'Qaala',
      exampleWordTranslation: 'He said',
    ),
  ];
}
