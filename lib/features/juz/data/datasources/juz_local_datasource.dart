import '../../../../core/constants/juz_boundaries.dart';
import '../../../../core/constants/surah_meta.dart';
import '../models/juz_summary_model.dart';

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
