import 'package:equatable/equatable.dart';

class HarakatMark extends Equatable {
  final String id;
  final String symbol;
  final String name;
  final String soundDescription;
  final String audioAssetPath;
  final String exampleLetterCombination;
  final String exampleWordArabic;
  final String exampleWordTransliteration;
  final String exampleWordTranslation;

  const HarakatMark({
    required this.id,
    required this.symbol,
    required this.name,
    required this.soundDescription,
    required this.audioAssetPath,
    required this.exampleLetterCombination,
    required this.exampleWordArabic,
    required this.exampleWordTransliteration,
    required this.exampleWordTranslation,
  });

  @override
  List<Object?> get props => [
        id,
        symbol,
        name,
        soundDescription,
        audioAssetPath,
        exampleLetterCombination,
        exampleWordArabic,
        exampleWordTransliteration,
        exampleWordTranslation,
      ];
}
