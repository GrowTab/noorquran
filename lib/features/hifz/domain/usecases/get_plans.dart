import '../entities/memorization_plan.dart';
import '../repositories/hifz_repository.dart';

class GetPlans {
  final HifzRepository repository;

  const GetPlans(this.repository);

  List<MemorizationPlan> call() => repository.getPlans();
}
