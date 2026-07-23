import '../entities/reciter.dart';

/// Contract for the Audio feature's reference data. Playback itself is
/// owned by `AudioPlayerController` (presentation layer) since it wraps a
/// stateful `just_audio` player instance rather than a request/response
/// data source — there is nothing to abstract behind Clean Architecture's
/// repository pattern there.
abstract class AudioRepository {
  List<Reciter> getReciters();
}
