import '../../../reader/data/models/ayah_model.dart';
import '../../domain/entities/juz_ayah.dart';

class JuzAyahModel extends JuzAyah {
  const JuzAyahModel({required super.ayah, required super.surahNumber, required super.surahNameEnglish});

  factory JuzAyahModel.fromJson({
    required Map<String, dynamic> arabicJson,
    required String translationText,
  }) {
    final surah = arabicJson['surah'] as Map<String, dynamic>;
    return JuzAyahModel(
      ayah: AyahModel.fromJson(arabicJson: arabicJson, translationText: translationText),
      surahNumber: surah['number'] as int,
      surahNameEnglish: surah['englishName'] as String,
    );
  }
}
