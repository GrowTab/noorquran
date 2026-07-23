import '../../domain/entities/juz_summary.dart';

class JuzSummaryModel extends JuzSummary {
  const JuzSummaryModel({
    required super.number,
    required super.startSurahName,
    required super.startAyahNumber,
    required super.endSurahName,
    required super.endAyahNumber,
  });
}
