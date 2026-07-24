import 'package:equatable/equatable.dart';

import 'reading_word.dart';

class ReadingPassage extends Equatable {
  final String id;
  final String title;
  final List<ReadingWord> words;

  const ReadingPassage({required this.id, required this.title, required this.words});

  @override
  List<Object?> get props => [id, title, words];
}
