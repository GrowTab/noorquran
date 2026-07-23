import '../entities/learner_stats.dart';
import '../repositories/learn_quran_repository.dart';

class GetLearnerStats {
  final LearnQuranRepository repository;

  const GetLearnerStats(this.repository);

  LearnerStats call() => repository.getLearnerStats();
}
