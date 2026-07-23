import 'package:hive/hive.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/last_read.dart';
import '../models/surah_summary_model.dart';

/// Persists Home-related state that has no server counterpart: last reading
/// position and recently played Surahs. Backed by Hive boxes injected via
/// Riverpod (see `core/di/core_providers.dart`).
abstract class HomeLocalDataSource {
  LastRead? getLastRead();
  Future<void> saveLastRead(LastRead lastRead);

  List<SurahSummaryModel> getRecentlyPlayed();
  Future<void> addRecentlyPlayed(SurahSummaryModel surah);

  List<SurahSummaryModel> getCachedSurahList();
  Future<void> cacheSurahList(List<SurahSummaryModel> surahs);
}

class HomeLocalDataSourceImpl implements HomeLocalDataSource {
  static const String _lastReadKey = 'last_read';
  static const String _recentlyPlayedKey = 'recently_played';
  static const String _surahListKey = 'surah_list_cache';
  static const int _maxRecentlyPlayed = 10;

  final Box lastReadBox;
  final Box recentlyPlayedBox;
  final Box settingsBox;

  const HomeLocalDataSourceImpl({
    required this.lastReadBox,
    required this.recentlyPlayedBox,
    required this.settingsBox,
  });

  @override
  LastRead? getLastRead() {
    final raw = lastReadBox.get(_lastReadKey);
    if (raw == null) return null;
    try {
      return LastRead.fromMap(Map<dynamic, dynamic>.from(raw as Map));
    } catch (_) {
      throw const CacheException('Corrupted last-read cache entry.');
    }
  }

  @override
  Future<void> saveLastRead(LastRead lastRead) async {
    await lastReadBox.put(_lastReadKey, lastRead.toMap());
  }

  @override
  List<SurahSummaryModel> getRecentlyPlayed() {
    final raw = recentlyPlayedBox.get(_recentlyPlayedKey) as List<dynamic>?;
    if (raw == null) return [];
    return raw
        .map((e) => SurahSummaryModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> addRecentlyPlayed(SurahSummaryModel surah) async {
    final current = getRecentlyPlayed()..removeWhere((s) => s.number == surah.number);
    current.insert(0, surah);
    final trimmed = current.take(_maxRecentlyPlayed).map((s) => s.toJson()).toList();
    await recentlyPlayedBox.put(_recentlyPlayedKey, trimmed);
  }

  @override
  List<SurahSummaryModel> getCachedSurahList() {
    final raw = settingsBox.get(_surahListKey) as List<dynamic>?;
    if (raw == null) throw const CacheException('No cached Surah list available offline.');
    return raw
        .map((e) => SurahSummaryModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  @override
  Future<void> cacheSurahList(List<SurahSummaryModel> surahs) async {
    await settingsBox.put(_surahListKey, surahs.map((s) => s.toJson()).toList());
  }
}
