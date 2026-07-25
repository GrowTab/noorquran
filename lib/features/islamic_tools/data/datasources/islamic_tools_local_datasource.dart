import 'package:hive/hive.dart';

import '../../domain/entities/custom_wird_item.dart';
import '../../domain/entities/tasbih_session.dart';

abstract class IslamicToolsLocalDataSource {
  Set<int> getFavoriteDivineNameNumbers();
  Future<void> saveFavoriteDivineNameNumbers(Set<int> numbers);

  TasbihSession getTasbihSession();
  Future<void> saveTasbihSession(TasbihSession session);

  List<CustomWirdItem> getCustomWirdItems();
  Future<void> saveCustomWirdItems(List<CustomWirdItem> items);
}

class IslamicToolsLocalDataSourceImpl implements IslamicToolsLocalDataSource {
  static const String _favoritesKey = 'favorite_divine_names';
  static const String _tasbihKey = 'tasbih_session';
  static const String _customWirdItemsKey = 'custom_wird_items';
  static const int _maxHistoryEntries = 200;

  final Box islamicToolsBox;

  const IslamicToolsLocalDataSourceImpl(this.islamicToolsBox);

  @override
  Set<int> getFavoriteDivineNameNumbers() {
    final raw = islamicToolsBox.get(_favoritesKey) as List<dynamic>?;
    if (raw == null) return {};
    return raw.cast<int>().toSet();
  }

  @override
  Future<void> saveFavoriteDivineNameNumbers(Set<int> numbers) =>
      islamicToolsBox.put(_favoritesKey, numbers.toList());

  @override
  TasbihSession getTasbihSession() {
    final raw = islamicToolsBox.get(_tasbihKey) as Map<dynamic, dynamic>?;
    if (raw == null) return const TasbihSession();
    final rawHistory = raw['history'] as List<dynamic>? ?? const [];
    final history = rawHistory
        .cast<Map<dynamic, dynamic>>()
        .map((e) => TasbihHistoryEntry(
              phraseId: e['phraseId'] as String? ?? '',
              title: e['title'] as String? ?? '',
              count: e['count'] as int? ?? 0,
              target: e['target'] as int? ?? 0,
              completedAt: DateTime.fromMillisecondsSinceEpoch(e['completedAt'] as int? ?? 0),
            ))
        .toList();
    return TasbihSession(
      phraseId: raw['phraseId'] as String? ?? 'subhanallah',
      title: raw['title'] as String? ?? 'SubhanAllah',
      arabicText: raw['arabicText'] as String? ?? 'سُبْحَانَ اللَّهِ',
      meaning: raw['meaning'] as String? ?? 'Glory be to Allah',
      count: raw['count'] as int? ?? 0,
      target: raw['target'] as int? ?? 33,
      vibrateEnabled: raw['vibrateEnabled'] as bool? ?? true,
      history: history,
    );
  }

  @override
  Future<void> saveTasbihSession(TasbihSession session) {
    final boundedHistory = session.history.take(_maxHistoryEntries).toList();
    return islamicToolsBox.put(_tasbihKey, {
      'phraseId': session.phraseId,
      'title': session.title,
      'arabicText': session.arabicText,
      'meaning': session.meaning,
      'count': session.count,
      'target': session.target,
      'vibrateEnabled': session.vibrateEnabled,
      'history': [
        for (final e in boundedHistory)
          {
            'phraseId': e.phraseId,
            'title': e.title,
            'count': e.count,
            'target': e.target,
            'completedAt': e.completedAt.millisecondsSinceEpoch,
          },
      ],
    });
  }

  @override
  List<CustomWirdItem> getCustomWirdItems() {
    final raw = islamicToolsBox.get(_customWirdItemsKey) as List<dynamic>? ?? const [];
    return raw
        .cast<Map<dynamic, dynamic>>()
        .map((e) => CustomWirdItem(
              id: e['id'] as String? ?? '',
              title: e['title'] as String? ?? '',
              arabicText: e['arabicText'] as String? ?? '',
              meaning: e['meaning'] as String? ?? '',
              surahNumber: e['surahNumber'] as int? ?? 1,
              ayahNumber: e['ayahNumber'] as int?,
              defaultTarget: e['defaultTarget'] as int? ?? 33,
            ))
        .toList();
  }

  @override
  Future<void> saveCustomWirdItems(List<CustomWirdItem> items) => islamicToolsBox.put(_customWirdItemsKey, [
        for (final item in items)
          {
            'id': item.id,
            'title': item.title,
            'arabicText': item.arabicText,
            'meaning': item.meaning,
            'surahNumber': item.surahNumber,
            'ayahNumber': item.ayahNumber,
            'defaultTarget': item.defaultTarget,
          },
      ]);
}
