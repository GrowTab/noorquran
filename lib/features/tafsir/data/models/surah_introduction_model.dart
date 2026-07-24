import '../../domain/entities/surah_introduction.dart';

class SurahIntroductionModel extends SurahIntroduction {
  const SurahIntroductionModel({
    required super.surahNumber,
    required super.nameArabic,
    required super.nameSimple,
    required super.translatedName,
    required super.revelationPlace,
    required super.revelationOrder,
    required super.versesCount,
    required super.source,
    super.overviewHtml,
    super.shortOverview,
  });

  factory SurahIntroductionModel.fromJson({
    required Map<String, dynamic> chapterJson,
    Map<String, dynamic>? infoJson,
  }) {
    final chapter = chapterJson['chapter'] as Map<String, dynamic>;
    final info = infoJson?['chapter_info'] as Map<String, dynamic>?;
    return SurahIntroductionModel(
      surahNumber: chapter['id'] as int,
      nameArabic: chapter['name_arabic'] as String,
      nameSimple: chapter['name_simple'] as String,
      translatedName: (chapter['translated_name'] as Map<String, dynamic>?)?['name'] as String? ?? '',
      revelationPlace: chapter['revelation_place'] as String? ?? 'unknown',
      revelationOrder: chapter['revelation_order'] as int? ?? 0,
      versesCount: chapter['verses_count'] as int? ?? 0,
      overviewHtml: info?['text'] as String?,
      shortOverview: info?['short_text'] as String?,
      source: info?['source'] as String? ?? 'Quran.com',
    );
  }

  factory SurahIntroductionModel.fromCacheJson(Map<String, dynamic> json) => SurahIntroductionModel(
        surahNumber: json['surahNumber'] as int,
        nameArabic: json['nameArabic'] as String,
        nameSimple: json['nameSimple'] as String,
        translatedName: json['translatedName'] as String,
        revelationPlace: json['revelationPlace'] as String,
        revelationOrder: json['revelationOrder'] as int,
        versesCount: json['versesCount'] as int,
        overviewHtml: json['overviewHtml'] as String?,
        shortOverview: json['shortOverview'] as String?,
        source: json['source'] as String,
      );

  Map<String, dynamic> toCacheJson() => {
        'surahNumber': surahNumber,
        'nameArabic': nameArabic,
        'nameSimple': nameSimple,
        'translatedName': translatedName,
        'revelationPlace': revelationPlace,
        'revelationOrder': revelationOrder,
        'versesCount': versesCount,
        'overviewHtml': overviewHtml,
        'shortOverview': shortOverview,
        'source': source,
      };
}
