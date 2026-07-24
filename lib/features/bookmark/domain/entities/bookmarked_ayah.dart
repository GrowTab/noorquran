import 'package:equatable/equatable.dart';

class BookmarkedAyah extends Equatable {
  final int globalAyahNumber;
  final int surahNumber;
  final String surahNameEnglish;
  final String surahNameArabic;
  final int ayahNumberInSurah;
  final String arabicText;
  final String translationText;
  final DateTime createdAt;

  const BookmarkedAyah({
    required this.globalAyahNumber,
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.surahNameArabic,
    required this.ayahNumberInSurah,
    required this.arabicText,
    required this.translationText,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        globalAyahNumber,
        surahNumber,
        surahNameEnglish,
        surahNameArabic,
        ayahNumberInSurah,
        arabicText,
        translationText,
        createdAt,
      ];
}
