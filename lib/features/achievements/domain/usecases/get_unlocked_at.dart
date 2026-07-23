import '../repositories/achievements_repository.dart';

class GetUnlockedAt {
  final AchievementsRepository repository;

  const GetUnlockedAt(this.repository);

  Map<String, DateTime> call() => repository.getUnlockedAt();
}
