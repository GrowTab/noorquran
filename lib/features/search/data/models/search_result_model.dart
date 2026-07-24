import '../../domain/entities/search_result.dart';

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
