import '../entities/reciter.dart';
import '../repositories/audio_repository.dart';

class GetReciters {
  final AudioRepository repository;

  const GetReciters(this.repository);

  List<Reciter> call() => repository.getReciters();
}
