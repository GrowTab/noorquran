import 'package:equatable/equatable.dart';

/// A single Ayah the user has saved for later, with enough context (Surah
/// names, Arabic text, translation) to render a Bookmarks list without
/// re-fetching the Surah.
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
