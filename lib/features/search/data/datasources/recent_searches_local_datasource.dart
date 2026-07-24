import 'package:hive/hive.dart';

/// Persists the user's search history locally (Hive) so it survives app
/// restarts — latest first, deduplicated, capped at [_maxEntries].
abstract class RecentSearchesLocalDataSource {
  List<String> getRecentSearches();
  Future<void> addSearch(String query);
  Future<void> removeSearch(String query);
  Future<void> clearAll();
}

class RecentSearchesLocalDataSourceImpl implements RecentSearchesLocalDataSource {
  static const String _key = 'recent_searches';
  static const int _maxEntries = 20;

  final Box box;

  const RecentSearchesLocalDataSourceImpl(this.box);

  @override
  List<String> getRecentSearches() {
    final raw = box.get(_key) as List<dynamic>?;
    if (raw == null) return [];
    return raw.cast<String>();
  }

  @override
  Future<void> addSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    final current = getRecentSearches()..removeWhere((q) => q.toLowerCase() == trimmed.toLowerCase());
    current.insert(0, trimmed);
    await box.put(_key, current.take(_maxEntries).toList());
  }

  @override
  Future<void> removeSearch(String query) async {
    final current = getRecentSearches()..removeWhere((q) => q.toLowerCase() == query.toLowerCase());
    await box.put(_key, current);
  }

  @override
  Future<void> clearAll() async {
    await box.put(_key, <String>[]);
  }
}
