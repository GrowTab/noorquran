import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/achievements/domain/achievement_definitions.dart';
import 'package:noor_quran/features/achievements/domain/entities/achievement_context.dart';

void main() {
  test('achievement ids are unique', () {
    final ids = kAchievementDefinitions.map((d) => d.id).toSet();
    expect(ids.length, kAchievementDefinitions.length);
  });

  test('nothing is unlocked for a fresh context', () {
    const context = AchievementContext();
    for (final definition in kAchievementDefinitions) {
      expect(definition.isUnlocked(context), isFalse, reason: definition.id);
    }
  });

  test('first_ayah unlocks as soon as one Ayah is read', () {
    final definition = kAchievementDefinitions.firstWhere((d) => d.id == 'first_ayah');
    expect(definition.isUnlocked(const AchievementContext(totalAyahsRead: 1)), isTrue);
  });

  test('completed_quran only unlocks at 100% completion', () {
    final definition = kAchievementDefinitions.firstWhere((d) => d.id == 'completed_quran');
    expect(definition.isUnlocked(const AchievementContext(completionPercentage: 0.99)), isFalse);
    expect(definition.isUnlocked(const AchievementContext(completionPercentage: 1.0)), isTrue);
  });

  test('streak_7 and streak_30 use longestStreak, not currentStreak', () {
    final streak7 = kAchievementDefinitions.firstWhere((d) => d.id == 'streak_7');
    final streak30 = kAchievementDefinitions.firstWhere((d) => d.id == 'streak_30');
    const context = AchievementContext(currentStreak: 1, longestStreak: 10);

    expect(streak7.isUnlocked(context), isTrue);
    expect(streak30.isUnlocked(context), isFalse);
  });

  test('first_juz unlocks once any Juz has been completed', () {
    final definition = kAchievementDefinitions.firstWhere((d) => d.id == 'first_juz');
    expect(definition.isUnlocked(const AchievementContext(lastCompletedJuz: 1)), isTrue);
    expect(definition.isUnlocked(const AchievementContext()), isFalse);
  });
}
