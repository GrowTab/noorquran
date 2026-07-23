import 'package:equatable/equatable.dart';

/// Spaced-repetition review intervals (days) applied after each successful
/// review — a simplified fixed-interval scheme rather than a full SM-2.
const List<int> kReviewIntervalsDays = [1, 3, 7, 14, 30];

/// A single Ayah the user has marked as memorized, tracked for spaced-
/// repetition review and optionally flagged as "difficult".
class MemorizedAyah extends Equatable {
  final int globalAyahNumber;
  final int surahNumber;
  final String surahNameEnglish;
  final int ayahNumberInSurah;
  final DateTime memorizedAt;
  final bool isDifficult;
  final int reviewStage;
  final DateTime nextReviewAt;

  const MemorizedAyah({
    required this.globalAyahNumber,
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.ayahNumberInSurah,
    required this.memorizedAt,
    required this.nextReviewAt,
    this.isDifficult = false,
    this.reviewStage = 0,
  });

  bool get isDueForReview => !nextReviewAt.isAfter(DateTime.now());

  MemorizedAyah copyWith({bool? isDifficult, int? reviewStage, DateTime? nextReviewAt}) => MemorizedAyah(
        globalAyahNumber: globalAyahNumber,
        surahNumber: surahNumber,
        surahNameEnglish: surahNameEnglish,
        ayahNumberInSurah: ayahNumberInSurah,
        memorizedAt: memorizedAt,
        nextReviewAt: nextReviewAt ?? this.nextReviewAt,
        isDifficult: isDifficult ?? this.isDifficult,
        reviewStage: reviewStage ?? this.reviewStage,
      );

  @override
  List<Object?> get props => [
        globalAyahNumber,
        surahNumber,
        surahNameEnglish,
        ayahNumberInSurah,
        memorizedAt,
        isDifficult,
        reviewStage,
        nextReviewAt,
      ];
}
