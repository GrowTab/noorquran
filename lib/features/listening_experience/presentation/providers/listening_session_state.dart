import 'package:equatable/equatable.dart';

import '../../../audio/domain/entities/audio_track.dart';

/// What the Listening Session is doing to the current Ayah right now, so
/// the player UI can show a status like "Reciting" / "Translating" /
/// "Reflecting" instead of just play/pause.
enum ListeningStepPhase { idle, playingArabic, playingTranslation, pausing, reflecting }

/// Snapshot of an active Listening Experience session: the queue being
/// walked, which Ayah is current, and what step of its mode's sequence is
/// playing. Arabic playback itself still lives in [AudioPlayerState] — this
/// only tracks the sequencing on top of it.
class ListeningSessionState extends Equatable {
  final List<AudioTrack> queue;
  final int currentIndex;
  final bool isActive;
  final ListeningStepPhase phase;

  /// True only while Reflection Mode is waiting on [ListeningSessionController.continueManually].
  final bool awaitingManualContinue;

  const ListeningSessionState({
    this.queue = const [],
    this.currentIndex = 0,
    this.isActive = false,
    this.phase = ListeningStepPhase.idle,
    this.awaitingManualContinue = false,
  });

  AudioTrack? get currentTrack => queue.isEmpty ? null : queue[currentIndex.clamp(0, queue.length - 1)];

  ListeningSessionState copyWith({
    List<AudioTrack>? queue,
    int? currentIndex,
    bool? isActive,
    ListeningStepPhase? phase,
    bool? awaitingManualContinue,
  }) =>
      ListeningSessionState(
        queue: queue ?? this.queue,
        currentIndex: currentIndex ?? this.currentIndex,
        isActive: isActive ?? this.isActive,
        phase: phase ?? this.phase,
        awaitingManualContinue: awaitingManualContinue ?? this.awaitingManualContinue,
      );

  @override
  List<Object?> get props => [queue, currentIndex, isActive, phase, awaitingManualContinue];
}
