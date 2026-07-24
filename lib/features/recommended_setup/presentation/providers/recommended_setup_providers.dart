import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../downloads/presentation/providers/downloads_providers.dart';
import '../../data/recommended_setup_di.dart';
import '../../domain/entities/recommended_setup_preferences.dart';

const _reminderInterval = Duration(hours: 24);

/// Tracks whether/when the user has dismissed the first-launch download
/// recommendation, so it can be re-offered at most once every 24 hours.
/// Completion itself is never stored here — [downloadsNotifierProvider]'s
/// `DownloadStatus.isComplete` is the single source of truth for that, so
/// the recommendation naturally stops once the existing download finishes.
class RecommendedSetupNotifier extends Notifier<RecommendedSetupPreferences> {
  @override
  RecommendedSetupPreferences build() => ref.watch(recommendedSetupRepositoryProvider).getPreferences();

  /// Call once the recommendation prompt is actually presented to the user,
  /// so the 24-hour reminder window starts counting from now.
  Future<void> recordShown() async {
    final updated = state.copyWith(lastReminderTime: DateTime.now());
    await ref.read(recommendedSetupRepositoryProvider).savePreferences(updated);
    state = updated;
  }

  /// Call when the user taps "Maybe Later".
  Future<void> dismiss() async {
    final updated = RecommendedSetupPreferences(dismissed: true, lastReminderTime: DateTime.now());
    await ref.read(recommendedSetupRepositoryProvider).savePreferences(updated);
    state = updated;
  }
}

final recommendedSetupNotifierProvider = NotifierProvider<RecommendedSetupNotifier, RecommendedSetupPreferences>(
  RecommendedSetupNotifier.new,
);

/// Whether the first-launch recommendation should be presented right now:
/// the recommended download isn't complete or in progress, and either it
/// has never been shown before or more than 24 hours have passed since it
/// was last shown/dismissed.
final shouldShowRecommendedSetupProvider = Provider<bool>((ref) {
  final downloadStatus = ref.watch(downloadsNotifierProvider);
  if (downloadStatus.isComplete || downloadStatus.isDownloading) return false;

  final preferences = ref.watch(recommendedSetupNotifierProvider);
  final lastReminderTime = preferences.lastReminderTime;
  if (lastReminderTime == null) return true;

  return DateTime.now().difference(lastReminderTime) > _reminderInterval;
});
