import 'package:equatable/equatable.dart';

import 'achievement_context.dart';

/// Static description + unlock rule for one achievement. Kept Dart-only
/// (no Flutter imports) — the presentation layer maps [id] to an icon.
class AchievementDefinition extends Equatable {
  final String id;
  final String title;
  final String description;
  final bool Function(AchievementContext context) isUnlocked;

  const AchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.isUnlocked,
  });

  @override
  List<Object?> get props => [id, title, description];
}

/// One achievement evaluated against the current [AchievementContext],
/// with the persisted timestamp of when it was first unlocked (if any).
class Achievement extends Equatable {
  final AchievementDefinition definition;
  final bool unlocked;
  final DateTime? unlockedAt;

  const Achievement({required this.definition, required this.unlocked, this.unlockedAt});

  @override
  List<Object?> get props => [definition, unlocked, unlockedAt];
}
