import 'package:hive/hive.dart';

import '../models/voice_command_history_model.dart';

/// Persists recent voice command usage in Hive so the overlay can show
/// "recent" and "most used" commands across app restarts.
abstract class VoiceCommandLocalDataSource {
  List<VoiceCommandHistoryModel> getHistory();
  Future<void> recordUsage(VoiceCommandHistoryModel entry);
  Future<void> toggleFavorite(String rawText);
  Future<void> clearHistory();
}

class VoiceCommandLocalDataSourceImpl implements VoiceCommandLocalDataSource {
  static const String _historyKey = 'voice_command_history';
  static const int _maxEntries = 50;

  final Box historyBox;

  const VoiceCommandLocalDataSourceImpl({required this.historyBox});

  @override
  List<VoiceCommandHistoryModel> getHistory() {
    final raw = historyBox.get(_historyKey) as List<dynamic>?;
    if (raw == null) return [];
    return raw
        .map((e) => VoiceCommandHistoryModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList()
      ..sort((a, b) => b.lastUsedAt.compareTo(a.lastUsedAt));
  }

  @override
  Future<void> recordUsage(VoiceCommandHistoryModel entry) async {
    final current = getHistory();
    final existingIndex = current.indexWhere((e) => e.rawText == entry.rawText);

    if (existingIndex >= 0) {
      final existing = current[existingIndex];
      current[existingIndex] = VoiceCommandHistoryModel.fromEntity(
        existing.copyWith(lastUsedAt: entry.lastUsedAt, useCount: existing.useCount + 1),
      );
    } else {
      current.insert(0, entry);
    }

    final trimmed = current.length > _maxEntries ? current.sublist(0, _maxEntries) : current;
    await historyBox.put(_historyKey, trimmed.map((e) => e.toJson()).toList());
  }

  @override
  Future<void> toggleFavorite(String rawText) async {
    final current = getHistory();
    final index = current.indexWhere((e) => e.rawText == rawText);
    if (index < 0) return;

    current[index] = VoiceCommandHistoryModel.fromEntity(
      current[index].copyWith(isFavorite: !current[index].isFavorite),
    );
    await historyBox.put(_historyKey, current.map((e) => e.toJson()).toList());
  }

  @override
  Future<void> clearHistory() async {
    await historyBox.delete(_historyKey);
  }
}
