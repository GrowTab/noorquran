import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/collections/data/datasources/collection_local_datasource.dart';
import 'package:noor_quran/features/collections/data/models/collection_model.dart';
import 'package:noor_quran/features/collections/data/repositories/collection_repository_impl.dart';
import 'package:noor_quran/features/collections/domain/entities/collection.dart';

class MockCollectionLocalDataSource extends Mock implements CollectionLocalDataSource {}

void main() {
  late CollectionRepositoryImpl repository;
  late MockCollectionLocalDataSource localDataSource;

  setUp(() {
    localDataSource = MockCollectionLocalDataSource();
    repository = CollectionRepositoryImpl(localDataSource);
    registerFallbackValue(<CollectionModel>[]);
  });

  final tCollection = CollectionModel(
    id: 'c1',
    name: 'Favorites',
    isPreset: true,
    createdAt: DateTime(2026, 1, 1),
    ayahs: const [],
  );

  final tAyah = CollectionAyah(
    globalAyahNumber: 1,
    surahNumber: 1,
    surahNameEnglish: 'Al-Faatiha',
    surahNameArabic: 'الفاتحة',
    ayahNumberInSurah: 1,
    arabicText: 'بسم الله',
    translationText: 'In the name of Allah',
    addedAt: DateTime(2026, 1, 1),
  );

  test('getCollections returns collections from the local data source', () {
    when(() => localDataSource.getCollections()).thenReturn([tCollection]);

    final result = repository.getCollections();

    expect(result, equals([tCollection]));
  });

  test('addAyahToCollection adds the ayah to the matching collection only', () async {
    when(() => localDataSource.getCollections()).thenReturn([tCollection]);
    when(() => localDataSource.saveCollections(any())).thenAnswer((_) async {});

    final result = await repository.addAyahToCollection('c1', tAyah);

    expect(result, const Right(unit));
    final captured = verify(() => localDataSource.saveCollections(captureAny())).captured.single as List<CollectionModel>;
    expect(captured.single.ayahs, equals([tAyah]));
  });

  test('addAyahToCollection does not duplicate an already-saved ayah', () async {
    final withAyah = CollectionModel.fromEntity(tCollection.copyWith(ayahs: [tAyah]));
    when(() => localDataSource.getCollections()).thenReturn([withAyah]);
    when(() => localDataSource.saveCollections(any())).thenAnswer((_) async {});

    await repository.addAyahToCollection('c1', tAyah);

    final captured = verify(() => localDataSource.saveCollections(captureAny())).captured.single as List<CollectionModel>;
    expect(captured.single.ayahs.length, 1);
  });

  test('deleteCollection returns CacheFailure when the data source throws', () async {
    when(() => localDataSource.getCollections()).thenThrow(Exception('boom'));

    final result = await repository.deleteCollection('c1');

    expect(result, isA<Left>());
  });
}
