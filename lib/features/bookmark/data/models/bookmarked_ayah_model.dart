import '../../domain/entities/bookmarked_ayah.dart';

class BookmarkedAyahModel extends BookmarkedAyah {
  const BookmarkedAyahModel({
    required super.globalAyahNumber,
    required super.surahNumber,
    required super.surahNameEnglish,
    required super.surahNameArabic,
    required super.ayahNumberInSurah,
    required super.arabicText,
    required super.translationText,
    required super.createdAt,
  });

  factory BookmarkedAyahModel.fromJson(Map<String, dynamic> json) => BookmarkedAyahModel(
        globalAyahNumber: json['globalAyahNumber'] as int,
        surahNumber: json['surahNumber'] as int,
        surahNameEnglish: json['surahNameEnglish'] as String,
        surahNameArabic: json['surahNameArabic'] as String,
        ayahNumberInSurah: json['ayahNumberInSurah'] as int,
        arabicText: json['arabicText'] as String,
        translationText: json['translationText'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  factory BookmarkedAyahModel.fromEntity(BookmarkedAyah ayah) => BookmarkedAyahModel(
        globalAyahNumber: ayah.globalAyahNumber,
        surahNumber: ayah.surahNumber,
        surahNameEnglish: ayah.surahNameEnglish,
        surahNameArabic: ayah.surahNameArabic,
        ayahNumberInSurah: ayah.ayahNumberInSurah,
        arabicText: ayah.arabicText,
        translationText: ayah.translationText,
        createdAt: ayah.createdAt,
      );

  Map<String, dynamic> toJson() => {
        'globalAyahNumber': globalAyahNumber,
        'surahNumber': surahNumber,
        'surahNameEnglish': surahNameEnglish,
        'surahNameArabic': surahNameArabic,
        'ayahNumberInSurah': ayahNumberInSurah,
        'arabicText': arabicText,
        'translationText': translationText,
        'createdAt': createdAt.toIso8601String(),
      };
}
