import 'package:equatable/equatable.dart';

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
