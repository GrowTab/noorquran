import 'package:equatable/equatable.dart';

/// A single word within a reading passage or Surah line, shared by Module 7
/// (Interactive Reading) and Module 8 (Learn Surahs) for word-by-word audio.
class ReadingWord extends Equatable {
  final String id;
  final String arabic;
  final String transliteration;
  final String translation;
  final String audioAssetPath;

  const ReadingWord({
    required this.id,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.audioAssetPath,
  });

  @override
  List<Object?> get props => [id, arabic, transliteration, translation, audioAssetPath];
}
