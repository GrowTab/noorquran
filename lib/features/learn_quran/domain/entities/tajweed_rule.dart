import 'package:equatable/equatable.dart';

/// One Tajweed (recitation) rule backing Module 5. [highlightedLetterIndices]
/// are character positions within [exampleAyahArabic] that the detail screen
/// renders in an accent color to point out where the rule applies.
class TajweedRule extends Equatable {
  final String id;
  final String name;
  final String category;
  final String description;
  final String ruleExplanation;
  final String exampleAyahArabic;
  final String exampleAyahTransliteration;
  final List<int> highlightedLetterIndices;
  final String audioAssetPath;
  final String comparisonAudioAssetPath;

  const TajweedRule({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.ruleExplanation,
    required this.exampleAyahArabic,
    required this.exampleAyahTransliteration,
    required this.highlightedLetterIndices,
    required this.audioAssetPath,
    required this.comparisonAudioAssetPath,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        category,
        description,
        ruleExplanation,
        exampleAyahArabic,
        exampleAyahTransliteration,
        highlightedLetterIndices,
        audioAssetPath,
        comparisonAudioAssetPath,
      ];
}
