import '../../domain/entities/ayah.dart';

/// Built by zipping together the `ayahs` array from the Arabic-edition and
/// translation-edition responses of `GET /surah/{n}/{edition}` (same index,
/// same `numberInSurah` on both).
class AyahModel extends Ayah {
  const AyahModel({
    required super.globalNumber,
    required super.numberInSurah,
    required super.arabicText,
    required super.translationText,
    required super.page,
    required super.juz,
  });

  factory AyahModel.fromJson({
    required Map<String, dynamic> arabicJson,
    required String translationText,
  }) =>
      AyahModel(
        globalNumber: arabicJson['number'] as int,
        numberInSurah: arabicJson['numberInSurah'] as int,
        arabicText: arabicJson['text'] as String,
        translationText: translationText,
        page: arabicJson['page'] as int,
        juz: arabicJson['juz'] as int,
      );
}
