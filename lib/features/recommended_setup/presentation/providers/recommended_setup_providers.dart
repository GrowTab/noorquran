import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../downloads/presentation/providers/downloads_providers.dart';
import '../../data/recommended_setup_di.dart';
import '../../domain/entities/recommended_setup_preferences.dart';

const _reminderInterval = Duration(hours: 24);

class RecommendedSetupNotifier extends Notifier<RecommendedSetupPreferences> {
  @override
  RecommendedSetupPreferences build() => ref.watch(recommendedSetupRepositoryProvider).getPreferences();

  Future<void> recordShown() async {
    final updated = state.copyWith(lastReminderTime: DateTime.now());
    await ref.read(recommendedSetupRepositoryProvider).savePreferences(updated);
    state = updated;
  }

  Future<void> dismiss() async {
    final updated = RecommendedSetupPreferences(dismissed: true, lastReminderTime: DateTime.now());
    await ref.read(recommendedSetupRepositoryProvider).savePreferences(updated);
    state = updated;
  }
}

final recommendedSetupNotifierProvider = NotifierProvider<RecommendedSetupNotifier, RecommendedSetupPreferences>(
  RecommendedSetupNotifier.new,
);

final shouldShowRecommendedSetupProvider = Provider<bool>((ref) {
  final downloadStatus = ref.watch(downloadsNotifierProvider);
  if (downloadStatus.isComplete || downloadStatus.isDownloading) return false;

  final preferences = ref.watch(recommendedSetupNotifierProvider);
  final lastReminderTime = preferences.lastReminderTime;
  if (lastReminderTime == null) return true;

  return DateTime.now().difference(lastReminderTime) > _reminderInterval;
});
