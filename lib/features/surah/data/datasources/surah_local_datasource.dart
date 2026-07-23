import 'package:hive/hive.dart';

import '../../../../core/error/exceptions.dart';
import '../models/surah_model.dart';

/// Persists the cached Surah list (for offline browsing) and the set of
/// favorite Surah numbers, both via Hive.
abstract class SurahLocalDataSource {
  List<SurahModel> getCachedSurahs();
  Future<void> cacheSurahs(List<SurahModel> surahs);

  List<int> getFavoriteSurahNumbers();
  Future<void> toggleFavorite(int surahNumber);
}

class SurahLocalDataSourceImpl implements SurahLocalDataSource {
  static const String _surahListKey = 'surah_list_cache';
  static const String _favoritesKey = 'favorite_surah_numbers';

  final Box surahCacheBox;
  final Box favoritesBox;

  const SurahLocalDataSourceImpl({required this.surahCacheBox, required this.favoritesBox});

  @override
  List<SurahModel> getCachedSurahs() {
    final raw = surahCacheBox.get(_surahListKey) as List<dynamic>?;
    if (raw == null) throw const CacheException('No cached Surah list available offline.');
    return raw.map((e) => SurahModel.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  @override
  Future<void> cacheSurahs(List<SurahModel> surahs) async {
    await surahCacheBox.put(_surahListKey, surahs.map((s) => s.toJson()).toList());
  }

  @override
  List<int> getFavoriteSurahNumbers() {
    final raw = favoritesBox.get(_favoritesKey) as List<dynamic>?;
    if (raw == null) return [];
    return raw.cast<int>();
  }

  @override
  Future<void> toggleFavorite(int surahNumber) async {
    final current = getFavoriteSurahNumbers().toList();
    if (current.contains(surahNumber)) {
      current.remove(surahNumber);
    } else {
      current.add(surahNumber);
    }
    await favoritesBox.put(_favoritesKey, current);
  }
}
