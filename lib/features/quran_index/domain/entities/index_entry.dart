import 'package:equatable/equatable.dart';

enum QuranIndexCategory { prophets, people, places, nations, animals, mountains, objects, events }

extension QuranIndexCategoryLabel on QuranIndexCategory {
  String get label => switch (this) {
        QuranIndexCategory.prophets => 'Prophets',
        QuranIndexCategory.people => 'People',
        QuranIndexCategory.places => 'Places',
        QuranIndexCategory.nations => 'Nations',
        QuranIndexCategory.animals => 'Animals',
        QuranIndexCategory.mountains => 'Mountains',
        QuranIndexCategory.objects => 'Objects',
        QuranIndexCategory.events => 'Events',
      };
}

/// A verse reference cited under an [IndexEntry].
class IndexVerseRef extends Equatable {
  final int surahNumber;
  final String surahNameEnglish;
  final int ayahNumberInSurah;

  const IndexVerseRef({
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.ayahNumberInSurah,
  });

  @override
  List<Object?> get props => [surahNumber, surahNameEnglish, ayahNumberInSurah];
}

/// One entry in the Quran Index (a Prophet, place, nation, ...), with a
/// short description and every verse it links to.
class IndexEntry extends Equatable {
  final String id;
  final QuranIndexCategory category;
  final String name;
  final String description;
  final List<IndexVerseRef> verses;

  const IndexEntry({
    required this.id,
    required this.category,
    required this.name,
    required this.description,
    required this.verses,
  });

  @override
  List<Object?> get props => [id, category, name, description, verses];
}
