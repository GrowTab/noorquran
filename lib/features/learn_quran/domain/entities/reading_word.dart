import 'package:equatable/equatable.dart';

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
