import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/reading_progress/data/datasources/reading_progress_local_datasource.dart';
import 'package:noor_quran/features/reading_progress/data/models/reading_progress_model.dart';
import 'package:noor_quran/features/reading_progress/data/repositories/reading_progress_repository_impl.dart';

class MockReadingProgressLocalDataSource extends Mock implements ReadingProgressLocalDataSource {}

void main() {
  late ReadingProgressRepositoryImpl repository;
  late MockReadingProgressLocalDataSource localDataSource;

  setUp(() {
    localDataSource = MockReadingProgressLocalDataSource();
    repository = ReadingProgressRepositoryImpl(localDataSource);
    registerFallbackValue(const ReadingProgressModel());
  });

  test('getProgress returns the local data source snapshot', () {
    when(() => localDataSource.getProgress()).thenReturn(const ReadingProgressModel(readAyahNumbers: [1, 2]));

    final result = repository.getProgress();

    expect(result.readAyahNumbers, [1, 2]);
  });

  test('logAyahsRead merges new Ayahs into the existing set and today\'s log', () async {
    when(() => localDataSource.getProgress()).thenReturn(const ReadingProgressModel(readAyahNumbers: [1]));
    when(() => localDataSource.saveProgress(any())).thenAnswer((_) async {});

    final result = await repository.logAyahsRead([2, 3]);

    expect(result, const Right(unit));
    final captured = verify(() => localDataSource.saveProgress(captureAny())).captured.single as ReadingProgressModel;
    expect(captured.readAyahNumbers.toSet(), {1, 2, 3});
    expect(captured.dailyLog.values.single.toSet(), {2, 3});
  });

  test('setDailyGoal returns CacheFailure when the data source throws', () async {
    when(() => localDataSource.getProgress()).thenThrow(Exception('boom'));

    final result = await repository.setDailyGoal(20);

    expect(result, isA<Left>());
  });
}
