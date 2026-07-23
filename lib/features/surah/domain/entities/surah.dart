import 'package:equatable/equatable.dart';

/// Full Surah metadata for the browse/list experience, including the
/// user's favorite status. Deliberately independent from the Home feature's
/// lighter `SurahSummary` — each feature owns its own view of the data per
/// feature-first Clean Architecture.
class Surah extends Equatable {
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final String nameTranslation;
  final String revelationType;
  final int numberOfAyahs;
  final bool isFavorite;

  const Surah({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameTranslation,
    required this.revelationType,
    required this.numberOfAyahs,
    this.isFavorite = false,
  });

  Surah copyWith({bool? isFavorite}) => Surah(
        number: number,
        nameArabic: nameArabic,
        nameEnglish: nameEnglish,
        nameTranslation: nameTranslation,
        revelationType: revelationType,
        numberOfAyahs: numberOfAyahs,
        isFavorite: isFavorite ?? this.isFavorite,
      );

  @override
  List<Object?> get props =>
      [number, nameArabic, nameEnglish, nameTranslation, revelationType, numberOfAyahs, isFavorite];
}
