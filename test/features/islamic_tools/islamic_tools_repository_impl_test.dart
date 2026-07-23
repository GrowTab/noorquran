import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/islamic_tools/data/constants/divine_names_data.dart';
import 'package:noor_quran/features/islamic_tools/data/datasources/islamic_tools_local_datasource.dart';
import 'package:noor_quran/features/islamic_tools/data/repositories/islamic_tools_repository_impl.dart';
import 'package:noor_quran/features/islamic_tools/domain/entities/azkar_item.dart';
import 'package:noor_quran/features/islamic_tools/domain/entities/tasbih_session.dart';

class MockIslamicToolsLocalDataSource extends Mock implements IslamicToolsLocalDataSource {}

void main() {
  late IslamicToolsRepositoryImpl repository;
  late MockIslamicToolsLocalDataSource localDataSource;

  setUp(() {
    localDataSource = MockIslamicToolsLocalDataSource();
    repository = IslamicToolsRepositoryImpl(localDataSource);
    registerFallbackValue(<int>{});
    registerFallbackValue(const TasbihSession());
  });

  test('getDivineNames returns exactly 99 names, uniquely numbered 1-99', () {
    final names = repository.getDivineNames();

    expect(names.length, 99);
    expect(names.map((n) => n.number).toSet(), Set.from(List.generate(99, (i) => i + 1)));
    expect(names, same(kDivineNames));
  });

  test('getAzkar filters by category', () {
    final morning = repository.getAzkar(AzkarCategory.morning);
    final evening = repository.getAzkar(AzkarCategory.evening);

    expect(morning, isNotEmpty);
    expect(morning.every((a) => a.category == AzkarCategory.morning), isTrue);
    expect(evening.every((a) => a.category == AzkarCategory.evening), isTrue);
  });

  group('toggleFavoriteDivineName', () {
    test('adds the number when not already favorited', () async {
      when(() => localDataSource.getFavoriteDivineNameNumbers()).thenReturn({});
      when(() => localDataSource.saveFavoriteDivineNameNumbers(any())).thenAnswer((_) async {});

      final result = await repository.toggleFavoriteDivineName(1);

      expect(result, const Right(unit));
      verify(() => localDataSource.saveFavoriteDivineNameNumbers({1})).called(1);
    });

    test('removes the number when already favorited', () async {
      when(() => localDataSource.getFavoriteDivineNameNumbers()).thenReturn({1, 2});
      when(() => localDataSource.saveFavoriteDivineNameNumbers(any())).thenAnswer((_) async {});

      await repository.toggleFavoriteDivineName(1);

      verify(() => localDataSource.saveFavoriteDivineNameNumbers({2})).called(1);
    });
  });

  test('saveTasbihSession returns CacheFailure when the data source throws', () async {
    when(() => localDataSource.saveTasbihSession(any())).thenThrow(Exception('boom'));

    final result = await repository.saveTasbihSession(const TasbihSession(count: 5));

    expect(result, isA<Left>());
  });
}
