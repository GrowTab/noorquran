import '../domain/entities/reciter.dart';
import '../domain/repositories/audio_repository.dart';

class AudioRepositoryImpl implements AudioRepository {
  const AudioRepositoryImpl();

  @override
  List<Reciter> getReciters() => kAvailableReciters;
}
