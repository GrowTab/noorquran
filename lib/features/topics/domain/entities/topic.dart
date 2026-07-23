import 'package:equatable/equatable.dart';

/// A verse reference cited under a [Topic].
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

/// An Islamic topic (e.g. "Patience", "Mercy") with a curated list of
/// verses that speak to it.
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
