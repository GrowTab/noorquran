import 'package:equatable/equatable.dart';

/// Persisted user response to the first-launch download recommendation:
/// whether they dismissed it, and when, so it can be re-offered politely
/// (once every 24 hours) until the recommended download is complete.
class RecommendedSetupPreferences extends Equatable {
  final bool dismissed;
  final DateTime? lastReminderTime;

  const RecommendedSetupPreferences({this.dismissed = false, this.lastReminderTime});

  RecommendedSetupPreferences copyWith({bool? dismissed, DateTime? lastReminderTime}) => RecommendedSetupPreferences(
        dismissed: dismissed ?? this.dismissed,
        lastReminderTime: lastReminderTime ?? this.lastReminderTime,
      );

  @override
  List<Object?> get props => [dismissed, lastReminderTime];
}
