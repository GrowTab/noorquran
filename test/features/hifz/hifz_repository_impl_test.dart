import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/hifz/data/datasources/hifz_local_datasource.dart';
import 'package:noor_quran/features/hifz/data/models/memorization_plan_model.dart';
import 'package:noor_quran/features/hifz/data/models/memorized_ayah_model.dart';
import 'package:noor_quran/features/hifz/data/repositories/hifz_repository_impl.dart';

class MockHifzLocalDataSource extends Mock implements HifzLocalDataSource {}

void main() {
  late HifzRepositoryImpl repository;
  late MockHifzLocalDataSource localDataSource;

  setUp(() {
    localDataSource = MockHifzLocalDataSource();
    repository = HifzRepositoryImpl(localDataSource);
    registerFallbackValue(<MemorizationPlanModel>[]);
    registerFallbackValue(<MemorizedAyahModel>[]);
  });

  final tAyah = MemorizedAyahModel(
    globalAyahNumber: 1,
    surahNumber: 1,
    surahNameEnglish: 'Al-Faatiha',
    ayahNumberInSurah: 1,
    memorizedAt: DateTime(2026, 1, 1),
    nextReviewAt: DateTime(2026, 1, 1),
  );

  test('markMemorized replaces any existing entry for the same Ayah', () async {
    when(() => localDataSource.getMemorizedAyahs()).thenReturn([tAyah]);
    when(() => localDataSource.saveMemorizedAyahs(any())).thenAnswer((_) async {});

    final result = await repository.markMemorized(tAyah.copyWith(isDifficult: true));

    expect(result, const Right(unit));
    final captured =
        verify(() => localDataSource.saveMemorizedAyahs(captureAny())).captured.single as List<MemorizedAyahModel>;
    expect(captured.length, 1);
    expect(captured.single.isDifficult, isTrue);
  });

  group('recordReview', () {
    test('remembered: true advances to the next review stage and interval', () async {
      when(() => localDataSource.getMemorizedAyahs()).thenReturn([tAyah]);
      when(() => localDataSource.saveMemorizedAyahs(any())).thenAnswer((_) async {});

      await repository.recordReview(1, remembered: true);

      final captured =
          verify(() => localDataSource.saveMemorizedAyahs(captureAny())).captured.single as List<MemorizedAyahModel>;
      final updated = captured.single;
      expect(updated.reviewStage, 1);
      expect(updated.nextReviewAt.isAfter(DateTime.now().add(const Duration(days: 2))), isTrue);
    });

    test('remembered: false resets the review stage to 0', () async {
      final advanced = MemorizedAyahModel.fromEntity(tAyah.copyWith(reviewStage: 3));
      when(() => localDataSource.getMemorizedAyahs()).thenReturn([advanced]);
      when(() => localDataSource.saveMemorizedAyahs(any())).thenAnswer((_) async {});

      await repository.recordReview(1, remembered: false);

      final captured =
          verify(() => localDataSource.saveMemorizedAyahs(captureAny())).captured.single as List<MemorizedAyahModel>;
      expect(captured.single.reviewStage, 0);
    });
  });

  test('toggleDifficult flips only the matching Ayah', () async {
    when(() => localDataSource.getMemorizedAyahs()).thenReturn([tAyah]);
    when(() => localDataSource.saveMemorizedAyahs(any())).thenAnswer((_) async {});

    await repository.toggleDifficult(1);

    final captured =
        verify(() => localDataSource.saveMemorizedAyahs(captureAny())).captured.single as List<MemorizedAyahModel>;
    expect(captured.single.isDifficult, isTrue);
    expect(tAyah.isDifficult, isFalse);
  });

  test('deletePlan removes only the matching plan', () async {
    final plan = MemorizationPlanModel(
      id: 'p1',
      surahNumber: 1,
      surahNameEnglish: 'Al-Faatiha',
      startAyah: 1,
      endAyah: 7,
      dailyTargetAyahs: 5,
      createdAt: DateTime(2026, 1, 1),
    );
    when(() => localDataSource.getPlans()).thenReturn([plan]);
    when(() => localDataSource.savePlans(any())).thenAnswer((_) async {});

    final result = await repository.deletePlan('p1');

    expect(result, const Right(unit));
    final captured = verify(() => localDataSource.savePlans(captureAny())).captured.single as List<MemorizationPlanModel>;
    expect(captured, isEmpty);
  });
}
