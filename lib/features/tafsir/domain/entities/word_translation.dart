import 'package:equatable/equatable.dart';

/// One Arabic word within an Ayah, for the word-by-word study view.
/// [root] and [morphology] are only populated when the Quran.com API
/// actually returns them for this word — never guessed or filled in.
class WordTranslation extends Equatable {
  final int position;
  final String arabicText;
  final String? translation;
  final String? transliteration;
  final String? root;
  final String? morphology;

  const WordTranslation({
    required this.position,
    required this.arabicText,
    this.translation,
    this.transliteration,
    this.root,
    this.morphology,
  });

  @override
  List<Object?> get props => [position, arabicText, translation, transliteration, root, morphology];
}
