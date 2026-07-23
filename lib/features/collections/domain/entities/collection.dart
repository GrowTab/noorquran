import 'package:equatable/equatable.dart';

/// An Ayah saved inside a [Collection], with enough context to render it
/// without re-fetching the Surah.
class CollectionAyah extends Equatable {
  final int globalAyahNumber;
  final int surahNumber;
  final String surahNameEnglish;
  final String surahNameArabic;
  final int ayahNumberInSurah;
  final String arabicText;
  final String translationText;
  final DateTime addedAt;

  const CollectionAyah({
    required this.globalAyahNumber,
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.surahNameArabic,
    required this.ayahNumberInSurah,
    required this.arabicText,
    required this.translationText,
    required this.addedAt,
  });

  @override
  List<Object?> get props => [
        globalAyahNumber,
        surahNumber,
        surahNameEnglish,
        surahNameArabic,
        ayahNumberInSurah,
        arabicText,
        translationText,
        addedAt,
      ];
}

/// A user-organized group of verses, e.g. "Favorites", "Ramadan", "Duas", or
/// a custom collection the user created.
class Collection extends Equatable {
  final String id;
  final String name;
  final bool isPreset;
  final DateTime createdAt;
  final List<CollectionAyah> ayahs;

  const Collection({
    required this.id,
    required this.name,
    required this.isPreset,
    required this.createdAt,
    required this.ayahs,
  });

  Collection copyWith({List<CollectionAyah>? ayahs}) => Collection(
        id: id,
        name: name,
        isPreset: isPreset,
        createdAt: createdAt,
        ayahs: ayahs ?? this.ayahs,
      );

  @override
  List<Object?> get props => [id, name, isPreset, createdAt, ayahs];
}
