import '../../domain/entities/juz_detail.dart';
import 'juz_ayah_model.dart';

class JuzDetailModel extends JuzDetail {
  const JuzDetailModel({required super.juzNumber, required super.ayahs});

  factory JuzDetailModel.fromJson({
    required int juzNumber,
    required Map<String, dynamic> arabicJuzJson,
    required List<String> translationTexts,
  }) {
    final arabicAyahs = arabicJuzJson['ayahs'] as List<dynamic>;
    final ayahs = <JuzAyahModel>[
      for (var i = 0; i < arabicAyahs.length; i++)
        JuzAyahModel.fromJson(
          arabicJson: arabicAyahs[i] as Map<String, dynamic>,
          translationText: translationTexts[i],
        ),
    ];
    return JuzDetailModel(juzNumber: juzNumber, ayahs: ayahs);
  }
}
