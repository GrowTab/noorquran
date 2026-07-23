import '../../domain/entities/surah_detail.dart';
import 'ayah_model.dart';

class SurahDetailModel extends SurahDetail {
  const SurahDetailModel({
    required super.number,
    required super.nameArabic,
    required super.nameEnglish,
    required super.nameTranslation,
    required super.revelationType,
    required super.ayahs,
  });

  factory SurahDetailModel.fromJson({
    required Map<String, dynamic> arabicSurahJson,
    required List<String> translationTexts,
  }) {
    final arabicAyahs = arabicSurahJson['ayahs'] as List<dynamic>;
    final ayahs = <AyahModel>[
      for (var i = 0; i < arabicAyahs.length; i++)
        AyahModel.fromJson(
          arabicJson: arabicAyahs[i] as Map<String, dynamic>,
          translationText: translationTexts[i],
        ),
    ];

    return SurahDetailModel(
      number: arabicSurahJson['number'] as int,
      nameArabic: arabicSurahJson['name'] as String,
      nameEnglish: arabicSurahJson['englishName'] as String,
      nameTranslation: arabicSurahJson['englishNameTranslation'] as String,
      revelationType: arabicSurahJson['revelationType'] as String,
      ayahs: ayahs,
    );
  }
}
