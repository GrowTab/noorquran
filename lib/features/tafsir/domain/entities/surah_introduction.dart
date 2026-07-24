import 'package:equatable/equatable.dart';

/// Introduction/background for a Surah, sourced from quran.com's chapter
/// metadata and editorial chapter-info text. Any field the API doesn't
/// provide is left null and the UI must say so explicitly rather than
/// inventing content.
class SurahIntroduction extends Equatable {
  final int surahNumber;
  final String nameArabic;
  final String nameSimple;
  final String translatedName;
  final String revelationPlace;
  final int revelationOrder;
  final int versesCount;
  final String? overviewHtml;
  final String? shortOverview;
  final String source;

  const SurahIntroduction({
    required this.surahNumber,
    required this.nameArabic,
    required this.nameSimple,
    required this.translatedName,
    required this.revelationPlace,
    required this.revelationOrder,
    required this.versesCount,
    required this.source,
    this.overviewHtml,
    this.shortOverview,
  });

  bool get isMakki => revelationPlace.toLowerCase() == 'makkah';

  @override
  List<Object?> get props => [
        surahNumber,
        nameArabic,
        nameSimple,
        translatedName,
        revelationPlace,
        revelationOrder,
        versesCount,
        overviewHtml,
        shortOverview,
        source,
      ];
}
