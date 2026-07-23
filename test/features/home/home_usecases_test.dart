import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/home/domain/entities/surah_summary.dart';
import 'package:noor_quran/features/home/domain/repositories/home_repository.dart';
import 'package:noor_quran/features/home/domain/usecases/get_surah_list.dart';

class MockHomeRepository extends Mock implements HomeRepository {}

void main() {
  late MockHomeRepository repository;
  late GetSurahList useCase;

  setUp(() {
    repository = MockHomeRepository();
    useCase = GetSurahList(repository);
  });

  const tSurahs = [
    SurahSummary(
      number: 1,
      nameArabic: 'الفاتحة',
      nameEnglish: 'Al-Faatiha',
      nameTranslation: 'The Opening',
      revelationType: 'Meccan',
      numberOfAyahs: 7,
    ),
  ];

  test('GetSurahList delegates straight to the repository', () async {
    when(() => repository.getSurahList()).thenAnswer((_) async => const Right(tSurahs));

    final result = await useCase();

    expect(result, const Right(tSurahs));
    verify(() => repository.getSurahList()).called(1);
    verifyNoMoreInteractions(repository);
  });
}
