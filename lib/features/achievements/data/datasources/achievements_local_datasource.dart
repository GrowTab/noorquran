import 'package:hive/hive.dart';

abstract class AchievementsLocalDataSource {
  Map<String, DateTime> getUnlockedAt();
  Future<void> saveUnlockedAt(Map<String, DateTime> unlockedAt);

  bool getHasSharedVerse();
  Future<void> setHasSharedVerse();
}

class AchievementsLocalDataSourceImpl implements AchievementsLocalDataSource {
  static const String _key = 'unlocked_at';
  static const String _sharedKey = 'has_shared_verse';

  final Box achievementsBox;

  const AchievementsLocalDataSourceImpl(this.achievementsBox);

  @override
  Map<String, DateTime> getUnlockedAt() {
    final raw = achievementsBox.get(_key) as Map<dynamic, dynamic>?;
    if (raw == null) return {};
    return raw.map((key, value) => MapEntry(key as String, DateTime.parse(value as String)));
  }

  @override
  Future<void> saveUnlockedAt(Map<String, DateTime> unlockedAt) => achievementsBox.put(
        _key,
        unlockedAt.map((key, value) => MapEntry(key, value.toIso8601String())),
      );

  @override
  bool getHasSharedVerse() => achievementsBox.get(_sharedKey, defaultValue: false) as bool;

  @override
  Future<void> setHasSharedVerse() => achievementsBox.put(_sharedKey, true);
}
