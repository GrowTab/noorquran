import 'package:equatable/equatable.dart';

class TopicVerseRef extends Equatable {
  final int surahNumber;
  final String surahNameEnglish;
  final int ayahNumberInSurah;

  const TopicVerseRef({
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.ayahNumberInSurah,
  });

  @override
  List<Object?> get props => [surahNumber, surahNameEnglish, ayahNumberInSurah];
}

class Topic extends Equatable {
  final String id;
  final String name;
  final String description;
  final List<TopicVerseRef> verses;

  const Topic({
    required this.id,
    required this.name,
    required this.description,
    required this.verses,
  });

  @override
  List<Object?> get props => [id, name, description, verses];
}
