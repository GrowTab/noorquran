import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/notes/data/datasources/note_local_datasource.dart';
import 'package:noor_quran/features/notes/data/models/note_model.dart';
import 'package:noor_quran/features/notes/data/repositories/note_repository_impl.dart';
import 'package:noor_quran/features/notes/domain/entities/note.dart';

class MockNoteLocalDataSource extends Mock implements NoteLocalDataSource {}

void main() {
  late NoteRepositoryImpl repository;
  late MockNoteLocalDataSource localDataSource;

  setUp(() {
    localDataSource = MockNoteLocalDataSource();
    repository = NoteRepositoryImpl(localDataSource);
  });

  setUpAll(() {
    registerFallbackValue(NoteModel.fromEntity(
      Note(
        id: 'fallback',
        globalAyahNumber: 0,
        surahNumber: 0,
        surahNameEnglish: '',
        ayahNumberInSurah: 0,
        content: '',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
    ));
  });

  final tNote = Note(
    id: '1',
    globalAyahNumber: 1,
    surahNumber: 1,
    surahNameEnglish: 'Al-Faatiha',
    ayahNumberInSurah: 1,
    content: 'A reflection',
    createdAt: DateTime(2026, 1, 1),
    updatedAt: DateTime(2026, 1, 1),
  );

  test('getNotes returns notes from the local data source', () {
    when(() => localDataSource.getNotes()).thenReturn([NoteModel.fromEntity(tNote)]);

    final result = repository.getNotes();

    expect(result, equals([NoteModel.fromEntity(tNote)]));
  });

  test('getNotesForAyah filters by globalAyahNumber', () {
    final other = tNote.copyWith(content: 'other');
    when(() => localDataSource.getNotes()).thenReturn([
      NoteModel.fromEntity(tNote),
      NoteModel.fromEntity(Note(
        id: '2',
        globalAyahNumber: 2,
        surahNumber: 1,
        surahNameEnglish: 'Al-Faatiha',
        ayahNumberInSurah: 2,
        content: other.content,
        createdAt: DateTime(2026, 1, 1),
        updatedAt: DateTime(2026, 1, 1),
      )),
    ]);

    final result = repository.getNotesForAyah(1);

    expect(result, equals([NoteModel.fromEntity(tNote)]));
  });

  test('addNote delegates to local data source and returns Right', () async {
    when(() => localDataSource.addNote(any())).thenAnswer((_) async {});

    final result = await repository.addNote(tNote);

    expect(result, const Right(unit));
    verify(() => localDataSource.addNote(NoteModel.fromEntity(tNote))).called(1);
  });

  test('deleteNote returns CacheFailure when the data source throws', () async {
    when(() => localDataSource.deleteNote(any())).thenThrow(Exception('boom'));

    final result = await repository.deleteNote('1');

    expect(result, isA<Left>());
  });
}
