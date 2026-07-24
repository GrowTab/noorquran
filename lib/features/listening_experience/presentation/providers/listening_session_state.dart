import 'package:equatable/equatable.dart';

import '../../../audio/domain/entities/audio_track.dart';

enum ListeningStepPhase { idle, playingArabic, playingTranslation, pausing, reflecting }

class ListeningSessionState extends Equatable {
  final List<AudioTrack> queue;
  final int currentIndex;
  final bool isActive;
  final ListeningStepPhase phase;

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
