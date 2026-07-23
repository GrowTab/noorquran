import '../../domain/entities/surah_summary.dart';

/// Maps the `surah` object shape returned by AlQuran Cloud's
/// `GET /surah` endpoint, e.g.:
/// ```json
/// {"number":1,"name":"سورة الفاتحة","englishName":"Al-Faatiha",
///  "englishNameTranslation":"The Opening","numberOfAyahs":7,
///  "revelationType":"Meccan"}
/// ```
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
