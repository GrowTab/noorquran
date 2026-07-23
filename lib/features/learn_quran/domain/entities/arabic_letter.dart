import 'package:equatable/equatable.dart';

import 'letter_forms.dart';

/// One letter of the Arabic alphabet with everything the Module 1 (Alphabet)
/// lesson screen needs: the glyph itself, pronunciation guidance, a worked
/// example word, and its four positional [forms] (used here for static
/// display, and reused as-is by the future Letter Shapes module).
class ArabicLetter extends Equatable {
  final String id;
  final String letter;
  final String name;
  final String transliteration;
  final String pronunciationDescription;
  final String mouthPosition;
  final String tonguePosition;
  final String audioAssetPath;
  final String exampleWordArabic;
  final String exampleWordTransliteration;
  final String exampleWordTranslation;
  final LetterForms forms;

  const ArabicLetter({
    required this.id,
    required this.letter,
    required this.name,
    required this.transliteration,
    required this.pronunciationDescription,
    required this.mouthPosition,
    required this.tonguePosition,
    required this.audioAssetPath,
    required this.exampleWordArabic,
    required this.exampleWordTransliteration,
    required this.exampleWordTranslation,
    required this.forms,
  });

  @override
  List<Object?> get props => [
        id,
        letter,
        name,
        transliteration,
        pronunciationDescription,
        mouthPosition,
        tonguePosition,
        audioAssetPath,
        exampleWordArabic,
        exampleWordTransliteration,
        exampleWordTranslation,
        forms,
      ];
}
