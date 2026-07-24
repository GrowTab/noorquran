import 'package:equatable/equatable.dart';

import 'reading_word.dart';

class SurahLessonLine extends Equatable {
  final String id;
  final String arabic;
  final String transliteration;
  final String translation;
  final List<ReadingWord> words;
  final String audioAssetPath;

  const SurahLessonLine({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.words,
    required this.audioAssetPath,
  });

  @override
  List<Object?> get props => [id, arabic, transliteration, translation, words, audioAssetPath];
}
