import 'package:equatable/equatable.dart';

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
