import '../../domain/entities/daily_verse.dart';

class DailyVerseModel extends DailyVerse {
  const DailyVerseModel({
    required super.surahNumber,
    required super.surahNameEnglish,
    required super.ayahNumberInSurah,
    required super.arabicText,
    required super.translationText,
  });

  factory DailyVerseModel.fromAyahJson({
    required Map<String, dynamic> arabicAyahJson,
    required String translationText,
  }) {
    final surah = arabicAyahJson['surah'] as Map<String, dynamic>;
    return DailyVerseModel(
      surahNumber: surah['number'] as int,
      surahNameEnglish: surah['englishName'] as String,
      ayahNumberInSurah: arabicAyahJson['numberInSurah'] as int,
      arabicText: arabicAyahJson['text'] as String,
      translationText: translationText,
    );
  }
}
