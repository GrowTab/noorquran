import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/achievements/data/datasources/achievements_local_datasource.dart';
import 'package:noor_quran/features/achievements/data/repositories/achievements_repository_impl.dart';

class MockAchievementsLocalDataSource extends Mock implements AchievementsLocalDataSource {}

void main() {
  late AchievementsRepositoryImpl repository;
  late MockAchievementsLocalDataSource localDataSource;

  setUp(() {
    localDataSource = MockAchievementsLocalDataSource();
    repository = AchievementsRepositoryImpl(localDataSource);
    registerFallbackValue(<String, DateTime>{});
  });

  test('recordUnlock persists a new achievement id', () async {
    when(() => localDataSource.getUnlockedAt()).thenReturn({});
    when(() => localDataSource.saveUnlockedAt(any())).thenAnswer((_) async {});

    final now = DateTime(2026, 1, 1);
    final result = await repository.recordUnlock('first_ayah', now);

    expect(result, const Right(unit));
    verify(() => localDataSource.saveUnlockedAt({'first_ayah': now})).called(1);
  });

  test('recordUnlock is a no-op when the id is already recorded', () async {
    final existing = {'first_ayah': DateTime(2025, 1, 1)};
    when(() => localDataSource.getUnlockedAt()).thenReturn(existing);

    final result = await repository.recordUnlock('first_ayah', DateTime(2026, 1, 1));

    expect(result, const Right(unit));
    verifyNever(() => localDataSource.saveUnlockedAt(any()));
  });

  test('markVerseShared returns CacheFailure when the data source throws', () async {
    when(() => localDataSource.setHasSharedVerse()).thenThrow(Exception('boom'));

    final result = await repository.markVerseShared();

    expect(result, isA<Left>());
  });
}
