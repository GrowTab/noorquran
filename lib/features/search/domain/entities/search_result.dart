import 'package:equatable/equatable.dart';

/// One matching Ayah from `GET /search/{keyword}/all/{edition}` on
/// AlQuran Cloud.
class SearchResult extends Equatable {
  final int globalAyahNumber;
  final int surahNumber;
  final String surahNameEnglish;
  final String surahNameArabic;
  final int ayahNumberInSurah;
  final String matchedText;

  const SearchResult({
    required this.globalAyahNumber,
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.surahNameArabic,
    required this.ayahNumberInSurah,
    required this.matchedText,
  });

  @override
  List<Object?> get props =>
      [globalAyahNumber, surahNumber, surahNameEnglish, surahNameArabic, ayahNumberInSurah, matchedText];
}
