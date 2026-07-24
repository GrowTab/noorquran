import 'package:hive/hive.dart';

import '../models/surah_introduction_model.dart';
import '../models/tafsir_content_model.dart';
import '../models/tafsir_source_model.dart';

/// Offline cache for Tafsir sources/content/Surah introductions, plus the
/// user's preferred Tafsir source. Backed by two Hive boxes: a preferences
/// box (small, always in memory) and a cache box (grows as the user reads).
class TafsirLocalDataSource {
  static const String _sourcesKey = 'tafsir_sources';
  static const String _preferredSourceKey = 'preferred_tafsir_source_id';

  final Box preferencesBox;
  final Box cacheBox;

  const TafsirLocalDataSource({required this.preferencesBox, required this.cacheBox});

  List<TafsirSourceModel>? getCachedSources() {
    final raw = cacheBox.get(_sourcesKey) as List<dynamic>?;
    if (raw == null) return null;
    return raw.map((e) => TafsirSourceModel.fromCacheJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> cacheSources(List<TafsirSourceModel> sources) =>
      cacheBox.put(_sourcesKey, sources.map((s) => s.toCacheJson()).toList());

  String _tafsirCacheKey(int resourceId, String verseKey) => 'tafsir_${resourceId}_$verseKey';

  TafsirContentModel? getCachedTafsir({required int resourceId, required String verseKey}) {
    final raw = cacheBox.get(_tafsirCacheKey(resourceId, verseKey)) as Map<dynamic, dynamic>?;
    if (raw == null) return null;
    return TafsirContentModel.fromCacheJson(Map<String, dynamic>.from(raw));
  }

  Future<void> cacheTafsir(TafsirContentModel content) =>
      cacheBox.put(_tafsirCacheKey(content.resourceId, content.verseKey), content.toCacheJson());

  String _introCacheKey(int surahNumber) => 'surah_intro_$surahNumber';

  SurahIntroductionModel? getCachedSurahIntroduction(int surahNumber) {
    final raw = cacheBox.get(_introCacheKey(surahNumber)) as Map<dynamic, dynamic>?;
    if (raw == null) return null;
    return SurahIntroductionModel.fromCacheJson(Map<String, dynamic>.from(raw));
  }

  Future<void> cacheSurahIntroduction(SurahIntroductionModel introduction) =>
      cacheBox.put(_introCacheKey(introduction.surahNumber), introduction.toCacheJson());

  int? getPreferredSourceId() => preferencesBox.get(_preferredSourceKey) as int?;

  Future<void> setPreferredSourceId(int resourceId) => preferencesBox.put(_preferredSourceKey, resourceId);
}
