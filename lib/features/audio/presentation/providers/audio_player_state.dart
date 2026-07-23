import 'package:equatable/equatable.dart';
import 'package:just_audio/just_audio.dart';

import '../../domain/entities/audio_track.dart';
import '../../domain/entities/repeat_mode.dart';

/// Everything the Mini Player, Now Playing screen, and Reader auto-highlight
/// need to know about current playback, in one immutable snapshot.
class AudioPlayerState extends Equatable {
  final List<AudioTrack> queue;
  final int currentIndex;
  final bool isPlaying;
  final bool isBuffering;
  final Duration position;
  final Duration? duration;
  final double speed;
  final RepeatMode repeatMode;
  final int? abRepeatStartIndex;
  final int? abRepeatEndIndex;
  final DateTime? sleepTimerEndAt;
  final bool isCasting;
  final String? castDeviceName;

  const AudioPlayerState({
    this.queue = const [],
    this.currentIndex = 0,
    this.isPlaying = false,
    this.isBuffering = false,
    this.position = Duration.zero,
    this.duration,
    this.speed = 1.0,
    this.repeatMode = RepeatMode.none,
    this.abRepeatStartIndex,
    this.abRepeatEndIndex,
    this.sleepTimerEndAt,
    this.isCasting = false,
    this.castDeviceName,
  });

  AudioTrack? get currentTrack => queue.isEmpty ? null : queue[currentIndex.clamp(0, queue.length - 1)];

  bool get hasQueue => queue.isNotEmpty;

  bool get hasAbRepeatRange => abRepeatStartIndex != null && abRepeatEndIndex != null;

  bool get hasSleepTimer => sleepTimerEndAt != null;

  AudioPlayerState copyWith({
    List<AudioTrack>? queue,
    int? currentIndex,
    bool? isPlaying,
    bool? isBuffering,
    Duration? position,
    Duration? duration,
    double? speed,
    RepeatMode? repeatMode,
    int? abRepeatStartIndex,
    int? abRepeatEndIndex,
    bool clearAbRepeat = false,
    DateTime? sleepTimerEndAt,
    bool clearSleepTimer = false,
    bool? isCasting,
    String? castDeviceName,
    bool clearCastDeviceName = false,
  }) =>
      AudioPlayerState(
        queue: queue ?? this.queue,
        currentIndex: currentIndex ?? this.currentIndex,
        isPlaying: isPlaying ?? this.isPlaying,
        isBuffering: isBuffering ?? this.isBuffering,
        position: position ?? this.position,
        duration: duration ?? this.duration,
        speed: speed ?? this.speed,
        repeatMode: repeatMode ?? this.repeatMode,
        abRepeatStartIndex: clearAbRepeat ? null : (abRepeatStartIndex ?? this.abRepeatStartIndex),
        abRepeatEndIndex: clearAbRepeat ? null : (abRepeatEndIndex ?? this.abRepeatEndIndex),
        sleepTimerEndAt: clearSleepTimer ? null : (sleepTimerEndAt ?? this.sleepTimerEndAt),
        isCasting: isCasting ?? this.isCasting,
        castDeviceName: clearCastDeviceName ? null : (castDeviceName ?? this.castDeviceName),
      );

  @override
  List<Object?> get props => [
        queue,
        currentIndex,
        isPlaying,
        isBuffering,
        position,
        duration,
        speed,
        repeatMode,
        abRepeatStartIndex,
        abRepeatEndIndex,
        sleepTimerEndAt,
        isCasting,
        castDeviceName,
      ];
}

/// Maps `just_audio`'s [LoopMode] to our domain-facing [RepeatMode] and back,
/// keeping the mapping in one place instead of scattered inline.
extension RepeatModeMapping on RepeatMode {
  LoopMode toLoopMode() => switch (this) {
        RepeatMode.none => LoopMode.off,
        RepeatMode.repeatAyah => LoopMode.one,
        RepeatMode.repeatSurah => LoopMode.all,
      };
}
