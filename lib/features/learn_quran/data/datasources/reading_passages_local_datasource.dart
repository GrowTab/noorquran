import '../../domain/entities/reading_passage.dart';
import 'surah_lessons_local_datasource.dart';

/// Static seed data for Module 7 (Interactive Reading). Passages are derived
/// from Module 8's canonical Surah word lists (Al-Fatiha, An-Nas) rather
/// than duplicating the text, per the shared-content note in the task spec.
abstract class ReadingPassagesLocalDataSource {
  List<ReadingPassage> getAllPassages();
}

class ReadingPassagesLocalDataSourceImpl implements ReadingPassagesLocalDataSource {
  final SurahLessonsLocalDataSource _surahsDataSource;

  const ReadingPassagesLocalDataSourceImpl(this._surahsDataSource);

  @override
  List<ReadingPassage> getAllPassages() {
    final surahs = _surahsDataSource.getAllSurahs();
    final fatiha = surahs.firstWhere((s) => s.id == 'al_fatiha');
    final nas = surahs.firstWhere((s) => s.id == 'an_nas');

    return [
      ReadingPassage(
        id: 'reading_al_fatiha',
        title: 'Al-Fatiha (The Opening)',
        words: [for (final line in fatiha.lines) ...line.words],
      ),
      ReadingPassage(
        id: 'reading_an_nas',
        title: 'An-Nas (Mankind)',
        words: [for (final line in nas.lines) ...line.words],
      ),
    ];
  }
}
