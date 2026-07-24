import 'package:equatable/equatable.dart';

import 'achievement_context.dart';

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

class Achievement extends Equatable {
  final AchievementDefinition definition;
  final bool unlocked;
  final DateTime? unlockedAt;

  const Achievement({required this.definition, required this.unlocked, this.unlockedAt});

  @override
  List<Object?> get props => [definition, unlocked, unlockedAt];
}
