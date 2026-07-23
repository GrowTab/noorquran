import '../entities/memorized_ayah.dart';
import '../repositories/hifz_repository.dart';

class GetMemorizedAyahs {
  final HifzRepository repository;

  const GetMemorizedAyahs(this.repository);

  List<MemorizedAyah> call() => repository.getMemorizedAyahs();
}
