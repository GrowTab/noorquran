import 'package:hive/hive.dart';

import '../../domain/entities/recommended_setup_preferences.dart';

abstract class RecommendedSetupLocalDataSource {
  RecommendedSetupPreferences getPreferences();
  Future<void> savePreferences(RecommendedSetupPreferences preferences);
}

class RecommendedSetupLocalDataSourceImpl implements RecommendedSetupLocalDataSource {
  static const String _key = 'recommended_setup_preferences';

  final Box box;

  const RecommendedSetupLocalDataSourceImpl(this.box);

  @override
  RecommendedSetupPreferences getPreferences() {
    final raw = box.get(_key) as Map<dynamic, dynamic>?;
    if (raw == null) return const RecommendedSetupPreferences();

    return RecommendedSetupPreferences(
      dismissed: raw['dismissed'] as bool? ?? false,
      lastReminderTime:
          raw['lastReminderTime'] == null ? null : DateTime.parse(raw['lastReminderTime'] as String),
    );
  }

  @override
  Future<void> savePreferences(RecommendedSetupPreferences preferences) async {
    await box.put(_key, {
      'dismissed': preferences.dismissed,
      'lastReminderTime': preferences.lastReminderTime?.toIso8601String(),
    });
  }
}
