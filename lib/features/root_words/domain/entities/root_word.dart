import 'package:equatable/equatable.dart';

class DerivedWord extends Equatable {
  final String arabic;
  final String transliteration;
  final String meaning;

  const DerivedWord({required this.arabic, required this.transliteration, required this.meaning});

  @override
  List<Object?> get props => [arabic, transliteration, meaning];
}

class RootWordVerseRef extends Equatable {
  final int surahNumber;
  final String surahNameEnglish;
  final int ayahNumberInSurah;
  final String arabicWord;

  const RootWordVerseRef({
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.ayahNumberInSurah,
    required this.arabicWord,
  });

  @override
  List<Object?> get props => [surahNumber, surahNameEnglish, ayahNumberInSurah, arabicWord];
}

class RootWord extends Equatable {
  final String id;
  final String rootArabic;
  final String rootTransliteration;
  final String coreMeaning;
  final List<DerivedWord> derivedWords;
  final List<RootWordVerseRef> occurrences;

  const RootWord({
    required this.id,
    required this.rootArabic,
    required this.rootTransliteration,
    required this.coreMeaning,
    required this.derivedWords,
    required this.occurrences,
  });

  @override
  List<Object?> get props => [id, rootArabic, rootTransliteration, coreMeaning, derivedWords, occurrences];
}
