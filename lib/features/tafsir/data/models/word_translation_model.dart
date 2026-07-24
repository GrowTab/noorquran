import '../../domain/entities/word_translation.dart';

class WordTranslationModel extends WordTranslation {
  const WordTranslationModel({
    required super.position,
    required super.arabicText,
    super.translation,
    super.transliteration,
    super.root,
    super.morphology,
  });

  factory WordTranslationModel.fromJson(Map<String, dynamic> json) => WordTranslationModel(
        position: json['position'] as int,
        arabicText: json['text_uthmani'] as String? ?? json['text'] as String? ?? '',
        translation: (json['translation'] as Map<String, dynamic>?)?['text'] as String?,
        transliteration: (json['transliteration'] as Map<String, dynamic>?)?['text'] as String?,
        root: json['root'] as String?,
        morphology: json['morphology'] as String?,
      );
}
