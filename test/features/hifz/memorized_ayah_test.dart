import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/hifz/domain/entities/memorized_ayah.dart';

void main() {
  MemorizedAyah ayah({required DateTime nextReviewAt}) => MemorizedAyah(
        globalAyahNumber: 1,
        surahNumber: 1,
        surahNameEnglish: 'Al-Faatiha',
        ayahNumberInSurah: 1,
        memorizedAt: DateTime(2026, 1, 1),
        nextReviewAt: nextReviewAt,
      );

  test('isDueForReview is true once nextReviewAt has passed', () {
    final a = ayah(nextReviewAt: DateTime.now().subtract(const Duration(minutes: 1)));
    expect(a.isDueForReview, isTrue);
  });

  test('isDueForReview is false while nextReviewAt is in the future', () {
    final a = ayah(nextReviewAt: DateTime.now().add(const Duration(days: 1)));
    expect(a.isDueForReview, isFalse);
  });

  test('kReviewIntervalsDays is a non-empty ascending sequence', () {
    expect(kReviewIntervalsDays, isNotEmpty);
    for (var i = 1; i < kReviewIntervalsDays.length; i++) {
      expect(kReviewIntervalsDays[i], greaterThan(kReviewIntervalsDays[i - 1]));
    }
  });
}
