import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/bookmark/domain/entities/bookmarked_ayah.dart';
import 'package:noor_quran/features/bookmark/domain/repositories/bookmark_repository.dart';
import 'package:noor_quran/features/bookmark/domain/usecases/toggle_bookmark.dart';

class MockBookmarkRepository extends Mock implements BookmarkRepository {}

void main() {
  late MockBookmarkRepository repository;
  late ToggleBookmark useCase;

  setUpAll(() {
    registerFallbackValue(
      BookmarkedAyah(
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
    repository = MockBookmarkRepository();
    useCase = ToggleBookmark(repository);
  });

  final tAyah = BookmarkedAyah(
    globalAyahNumber: 5,
    surahNumber: 1,
    surahNameEnglish: 'Al-Faatiha',
    surahNameArabic: 'الفاتحة',
    ayahNumberInSurah: 5,
    arabicText: 'إِيَّاكَ نَعْبُدُ',
    translationText: 'It is You we worship',
    createdAt: DateTime(2026, 1, 1),
  );

  test('adds the Ayah when it is not already bookmarked', () async {
    when(() => repository.isBookmarked(5)).thenReturn(false);
    when(() => repository.addBookmark(any())).thenAnswer((_) async => const Right(unit));

    await useCase(tAyah);

    verify(() => repository.addBookmark(tAyah)).called(1);
    verifyNever(() => repository.removeBookmark(any()));
  });

  test('removes the Ayah when it is already bookmarked', () async {
    when(() => repository.isBookmarked(5)).thenReturn(true);
    when(() => repository.removeBookmark(5)).thenAnswer((_) async => const Right(unit));

    await useCase(tAyah);

    verify(() => repository.removeBookmark(5)).called(1);
    verifyNever(() => repository.addBookmark(any()));
  });
}
