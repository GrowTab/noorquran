import 'package:equatable/equatable.dart';

/// Lightweight Surah metadata used across the Home feature (Popular Surahs,
/// Continue Reading card). The full Surah feature has its own richer entity;
/// this one intentionally stays minimal to avoid a cross-feature dependency.
class SurahSummary extends Equatable {
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final String nameTranslation;
  final String revelationType;
  final int numberOfAyahs;

  const SurahSummary({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.nameTranslation,
    required this.revelationType,
    required this.numberOfAyahs,
  });

  @override
  List<Object?> get props => [number, nameArabic, nameEnglish, nameTranslation, revelationType, numberOfAyahs];
}
