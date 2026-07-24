import '../../domain/entities/surah_summary.dart';

class SurahSummaryModel extends SurahSummary {
  const SurahSummaryModel({
    required super.number,
    required super.nameArabic,
    required super.nameEnglish,
    required super.nameTranslation,
    required super.revelationType,
    required super.numberOfAyahs,
  });

  factory SurahSummaryModel.fromJson(Map<String, dynamic> json) => SurahSummaryModel(
        number: json['number'] as int,
        nameArabic: json['name'] as String,
        nameEnglish: json['englishName'] as String,
        nameTranslation: json['englishNameTranslation'] as String,
        revelationType: json['revelationType'] as String,
        numberOfAyahs: json['numberOfAyahs'] as int,
      );

  Map<String, dynamic> toJson() => {
        'number': number,
        'name': nameArabic,
        'englishName': nameEnglish,
        'englishNameTranslation': nameTranslation,
        'revelationType': revelationType,
        'numberOfAyahs': numberOfAyahs,
      };
}
