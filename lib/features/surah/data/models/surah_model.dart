import '../../domain/entities/surah.dart';

/// Maps the `surah` object shape returned by AlQuran Cloud's
/// `GET /surah` endpoint.
class SurahModel extends Surah {
  const SurahModel({
    required super.number,
    required super.nameArabic,
    required super.nameEnglish,
    required super.nameTranslation,
    required super.revelationType,
    required super.numberOfAyahs,
    super.isFavorite = false,
  });

  factory SurahModel.fromJson(Map<String, dynamic> json) => SurahModel(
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

  SurahModel withFavorite(bool favorite) => SurahModel(
        number: number,
        nameArabic: nameArabic,
        nameEnglish: nameEnglish,
        nameTranslation: nameTranslation,
        revelationType: revelationType,
        numberOfAyahs: numberOfAyahs,
        isFavorite: favorite,
      );
}
