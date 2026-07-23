import 'package:equatable/equatable.dart';

import 'reading_word.dart';

/// A short passage broken into tappable words, backing Module 7
/// (Interactive Reading).
class ReadingPassage extends Equatable {
  final String id;
  final String title;
  final List<ReadingWord> words;

  const ReadingPassage({required this.id, required this.title, required this.words});

  @override
  List<Object?> get props => [id, title, words];
}
