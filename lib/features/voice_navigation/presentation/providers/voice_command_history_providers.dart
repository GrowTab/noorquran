import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/voice_command_history_model.dart';
import '../../data/voice_navigation_di.dart';
import '../../domain/entities/voice_command.dart';
import '../../domain/entities/voice_command_history_entry.dart';

class VoiceCommandHistoryNotifier extends Notifier<List<VoiceCommandHistoryEntry>> {
  @override
  List<VoiceCommandHistoryEntry> build() => ref.watch(voiceCommandLocalDataSourceProvider).getHistory();

  Future<void> record({required String rawText, required VoiceCommandType type}) async {
    await ref.read(voiceCommandLocalDataSourceProvider).recordUsage(
          VoiceCommandHistoryModel(rawText: rawText, type: type, lastUsedAt: DateTime.now()),
        );
    state = ref.read(voiceCommandLocalDataSourceProvider).getHistory();
  }

  Future<void> toggleFavorite(String rawText) async {
    await ref.read(voiceCommandLocalDataSourceProvider).toggleFavorite(rawText);
    state = ref.read(voiceCommandLocalDataSourceProvider).getHistory();
  }

  Future<void> clear() async {
    await ref.read(voiceCommandLocalDataSourceProvider).clearHistory();
    state = const [];
  }
}

final voiceCommandHistoryProvider =
    NotifierProvider<VoiceCommandHistoryNotifier, List<VoiceCommandHistoryEntry>>(VoiceCommandHistoryNotifier.new);

/// Most recently used commands, most-recent first.
final recentVoiceCommandsProvider = Provider<List<VoiceCommandHistoryEntry>>((ref) {
  return ref.watch(voiceCommandHistoryProvider).take(10).toList();
});

/// Commands used most often, highest use-count first.
final mostUsedVoiceCommandsProvider = Provider<List<VoiceCommandHistoryEntry>>((ref) {
  final history = [...ref.watch(voiceCommandHistoryProvider)];
  history.sort((a, b) => b.useCount.compareTo(a.useCount));
  return history.take(10).toList();
});

final favoriteVoiceCommandsProvider = Provider<List<VoiceCommandHistoryEntry>>((ref) {
  return ref.watch(voiceCommandHistoryProvider).where((e) => e.isFavorite).toList();
});
