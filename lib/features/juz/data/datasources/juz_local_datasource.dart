import '../../../../core/constants/juz_boundaries.dart';
import '../../../../core/constants/surah_meta.dart';
import '../models/juz_summary_model.dart';

/// Derives the 30 Juz boundaries from the static [kJuzStarts]/
/// [kSurahMetaTable] reference data — no network or disk I/O needed, so
/// the Juz list always works offline.
abstract class JuzLocalDataSource {
  List<JuzSummaryModel> getAllJuz();
}

class JuzLocalDataSourceImpl implements JuzLocalDataSource {
  const JuzLocalDataSourceImpl();

  @override
  List<JuzSummaryModel> getAllJuz() {
    final nameBySurah = {for (final s in kSurahMetaTable) s.number: s.nameEnglish};

    return computeJuzBoundaries()
        .map((b) => JuzSummaryModel(
              number: b.juzNumber,
              startSurahName: nameBySurah[b.startSurahNumber]!,
              startAyahNumber: b.startAyahNumber,
              endSurahName: nameBySurah[b.endSurahNumber]!,
              endAyahNumber: b.endAyahNumber,
            ))
        .toList();
  }
}
