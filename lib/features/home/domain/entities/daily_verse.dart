import 'package:equatable/equatable.dart';

/// A single Ayah with its translation, used for the Home screen's "Daily
/// Verse" card. Deliberately separate from the Reader feature's richer Ayah
/// entity to avoid coupling Home to Reader internals.
class DailyVerse extends Equatable {
  final int surahNumber;
  final String surahNameEnglish;
  final int ayahNumberInSurah;
  final String arabicText;
  final String translationText;

  const DailyVerse({
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.ayahNumberInSurah,
    required this.arabicText,
    required this.translationText,
  });

  @override
  List<Object?> get props => [surahNumber, surahNameEnglish, ayahNumberInSurah, arabicText, translationText];
}
