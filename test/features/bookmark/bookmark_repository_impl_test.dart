import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/bookmark/data/datasources/bookmark_local_datasource.dart';
import 'package:noor_quran/features/bookmark/data/models/bookmarked_ayah_model.dart';
import 'package:noor_quran/features/bookmark/data/repositories/bookmark_repository_impl.dart';
import 'package:noor_quran/features/bookmark/domain/entities/bookmarked_ayah.dart';

class MockLocalDataSource extends Mock implements BookmarkLocalDataSource {}

void main() {
  late BookmarkRepositoryImpl repository;
  late MockLocalDataSource localDataSource;

  setUpAll(() {
    registerFallbackValue(
      BookmarkedAyahModel(
        globalAyahNumber: 0,
        surahNumber: 0,
        surahNameEnglish: '',
        surahNameArabic: '',
        ayahNumberInSurah: 0,
        arabicText: '',
        translationText: '',
        createdAt: DateTime(2026),
      ),
    );
  });

  setUp(() {
    localDataSource = MockLocalDataSource();
    repository = BookmarkRepositoryImpl(localDataSource);
  });

  final tAyah = BookmarkedAyah(
    globalAyahNumber: 1,
    surahNumber: 1,
    surahNameEnglish: 'Al-Faatiha',
    surahNameArabic: 'الفاتحة',
    ayahNumberInSurah: 1,
    arabicText: 'بِسْمِ اللَّهِ',
    translationText: 'In the name of Allah',
    createdAt: DateTime(2026, 1, 1),
  );

  test('getBookmarks delegates directly to the local datasource', () {
    when(() => localDataSource.getBookmarks()).thenReturn([BookmarkedAyahModel.fromEntity(tAyah)]);

    expect(repository.getBookmarks(), [BookmarkedAyahModel.fromEntity(tAyah)]);
  });

  test('isBookmarked delegates directly to the local datasource', () {
    when(() => localDataSource.isBookmarked(1)).thenReturn(true);

    expect(repository.isBookmarked(1), isTrue);
  });

  test('addBookmark returns Right(unit) on success', () async {
    when(() => localDataSource.addBookmark(any())).thenAnswer((_) async {});

    final result = await repository.addBookmark(tAyah);

    expect(result.isRight(), isTrue);
    verify(() => localDataSource.addBookmark(any())).called(1);
  });

  test('removeBookmark returns Left(CacheFailure) when the datasource throws', () async {
    when(() => localDataSource.removeBookmark(1)).thenThrow(Exception('boom'));

    final result = await repository.removeBookmark(1);

    expect(result.isLeft(), isTrue);
  });
}
