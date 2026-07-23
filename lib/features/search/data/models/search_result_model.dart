import '../../domain/entities/search_result.dart';

/// Maps one entry of the `matches` array from
/// `GET /search/{keyword}/all/{edition}`, e.g.:
/// ```json
/// {"number": 262, "text": "...", "surah": {"number": 2, "name": "...",
///  "englishName": "Al-Baqara"}, "numberInSurah": 216}
/// ```
class SearchResultModel extends SearchResult {
  const SearchResultModel({
    required super.globalAyahNumber,
    required super.surahNumber,
    required super.surahNameEnglish,
    required super.surahNameArabic,
    required super.ayahNumberInSurah,
    required super.matchedText,
  });

  factory SearchResultModel.fromJson(Map<String, dynamic> json) {
    final surah = json['surah'] as Map<String, dynamic>;
    return SearchResultModel(
      globalAyahNumber: json['number'] as int,
      surahNumber: surah['number'] as int,
      surahNameEnglish: surah['englishName'] as String,
      surahNameArabic: surah['name'] as String,
      ayahNumberInSurah: json['numberInSurah'] as int,
      matchedText: json['text'] as String,
    );
  }
}
