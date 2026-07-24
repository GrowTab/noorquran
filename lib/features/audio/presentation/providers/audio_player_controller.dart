import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter_chrome_cast/entities.dart';
import 'package:flutter_chrome_cast/enums.dart';
import 'package:flutter_chrome_cast/media.dart';
import 'package:flutter_chrome_cast/models.dart';
import 'package:flutter_chrome_cast/session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';

import '../../domain/entities/audio_track.dart';
import '../../domain/entities/repeat_mode.dart';
import 'audio_player_state.dart';

const Duration _kFadeDuration = Duration(milliseconds: 600);

/// Owns the single `just_audio` [AudioPlayer] instance for the whole app and
/// exposes it as an immutable [AudioPlayerState] snapshot. A full Surah's
/// Ayahs are loaded as a [ConcatenatingAudioSource] so Next/Previous Ayah,
/// gapless auto-advance, and Repeat Ayah/Surah all come from `just_audio`
/// directly rather than being reimplemented here. AB-range repeat and the
/// sleep timer are the two behaviors `just_audio` has no native support for,
/// so they're layered on top by watching the existing streams.
class AudioPlayerController extends Notifier<AudioPlayerState> {
  late final AudioPlayer _player;
  Timer? _sleepTimer;
  StreamSubscription<GoogleCastSession?>? _castSessionSub;
  StreamSubscription<GoggleCastMediaStatus?>? _castMediaStatusSub;
  StreamSubscription<Duration>? _castPositionSub;

  @override
  AudioPlayerState build() {
    _player = AudioPlayer();

    _player.playerStateStream.listen((playerState) {
      if (state.isCasting) return;
      state = state.copyWith(
        isPlaying: playerState.playing,
        isBuffering: playerState.processingState == ProcessingState.buffering ||
            playerState.processingState == ProcessingState.loading,
      );
    });
    _player.positionStream.listen((position) {
      if (state.isCasting) return;
      state = state.copyWith(position: position);
    });
    _player.durationStream.listen((duration) {
      if (state.isCasting) return;
      state = state.copyWith(duration: duration);
    });
    _player.currentIndexStream.listen((index) {
      if (index == null || state.isCasting) return;
      state = state.copyWith(currentIndex: index);
      if (state.hasAbRepeatRange && index > state.abRepeatEndIndex!) {
        _player.seek(Duration.zero, index: state.abRepeatStartIndex);
      }
    });

    _castSessionSub = GoogleCastSessionManager.instance.currentSessionStream.listen((session) {
      final isConnected =
          session != null && GoogleCastSessionManager.instance.connectionState == GoogleCastConnectState.connected;
      if (isConnected && !state.isCasting) {
        _beginCasting(session.device?.friendlyName);
      } else if (!isConnected && state.isCasting) {
        _endCasting();
      }
    });

    ref.onDispose(() {
      _sleepTimer?.cancel();
      _castSessionSub?.cancel();
      _castMediaStatusSub?.cancel();
      _castPositionSub?.cancel();
      _player.dispose();
    });

    return const AudioPlayerState();
  }

  Future<void> playQueue(List<AudioTrack> queue, {int startIndex = 0}) async {
    state = state.copyWith(queue: queue, currentIndex: startIndex, position: Duration.zero);

    if (state.isCasting) {
      await _loadCastQueue(startIndex: startIndex, playPosition: Duration.zero);
      return;
    }

    final source = ConcatenatingAudioSource(
      children: [
        for (final track in queue)
          AudioSource.uri(
            Uri.parse(track.audioUrl),
            tag: MediaItem(
              id: track.globalAyahNumber.toString(),
              title: 'Ayah ${track.ayahNumberInSurah}',
              album: track.surahNameEnglish,
            ),
          ),
      ],
    );

    await _player.setAudioSource(source, initialIndex: startIndex);
    await _player.setVolume(0);
    // `play()` doesn't resolve until playback stops/pauses/completes, so it
    // must never be awaited here — doing so previously left the fade-in
    // running only after the Ayah had already finished playing at volume 0,
    // i.e. silently. Fire it and let the fade run concurrently. Errors (e.g.
    // no network for a remote audio source) are caught so they surface via
    // `playerStateStream` instead of becoming an unhandled async error.
    unawaited(_player.play().catchError((_) {}));
    await _fadeVolume(from: 0, to: 1);
  }

  /// Plays a single [AudioTrack] to completion, for the Listening
  /// Experience's Ayah-by-Ayah sequencing — reuses the same [_player]
  /// instance as [playQueue] rather than creating a second one.
  Future<void> playSingleAndWaitCompletion(AudioTrack track) async {
    await playQueue([track], startIndex: 0);
    await _player.processingStateStream.firstWhere((s) => s == ProcessingState.completed);
  }

  Future<void> togglePlayPause() async {
    if (state.isCasting) {
      final isPlaying = GoogleCastRemoteMediaClient.instance.mediaStatus?.playerState == CastMediaPlayerState.playing;
      if (isPlaying) {
        await GoogleCastRemoteMediaClient.instance.pause();
      } else {
        await GoogleCastRemoteMediaClient.instance.play();
      }
      return;
    }

    if (_player.playing) {
      await _fadeVolume(from: _player.volume, to: 0);
      await _player.pause();
    } else {
      await _player.setVolume(0);
      unawaited(_player.play().catchError((_) {}));
      await _fadeVolume(from: 0, to: 1);
    }
  }

  Future<void> stop() async {
    if (state.isCasting) {
      await GoogleCastRemoteMediaClient.instance.stop();
    } else {
      await _fadeVolume(from: _player.volume, to: 0);
      await _player.stop();
    }
    _sleepTimer?.cancel();
    _sleepTimer = null;
    state = state.copyWith(
      queue: [],
      currentIndex: 0,
      position: Duration.zero,
      clearAbRepeat: true,
      clearSleepTimer: true,
    );
  }

  /// Starts casting the current queue to [device]. The rest of the
  /// transition (pausing local playback, loading the cast queue, mirroring
  /// playback state) happens automatically once the session connects, via
  /// the listener set up in [build].
  Future<void> castTo(GoogleCastDevice device) => GoogleCastSessionManager.instance.startSessionWithDevice(device);

  /// Ends the active Cast session and hands playback back to the local
  /// player, from wherever the TV left off.
  Future<void> stopCasting() => GoogleCastSessionManager.instance.endSessionAndStopCasting();

  Future<void> _beginCasting(String? deviceName) async {
    if (state.queue.isEmpty) return;

    final resumePosition = _player.position;
    await _fadeVolume(from: _player.volume, to: 0);
    await _player.pause();

    state = state.copyWith(isCasting: true, castDeviceName: deviceName, clearCastDeviceName: deviceName == null);

    await _loadCastQueue(startIndex: state.currentIndex, playPosition: resumePosition);

    _castMediaStatusSub?.cancel();
    _castMediaStatusSub = GoogleCastRemoteMediaClient.instance.mediaStatusStream.listen(_onCastMediaStatus);
    _castPositionSub?.cancel();
    _castPositionSub = GoogleCastRemoteMediaClient.instance.playerPositionStream.listen((position) {
      state = state.copyWith(position: position);
    });
  }

  Future<void> _endCasting() async {
    await _castMediaStatusSub?.cancel();
    await _castPositionSub?.cancel();
    _castMediaStatusSub = null;
    _castPositionSub = null;

    final resumeIndex = state.currentIndex;
    final resumePosition = state.position;
    state = state.copyWith(isCasting: false, isPlaying: false, clearCastDeviceName: true);

    if (state.queue.isNotEmpty) {
      await _player.seek(resumePosition, index: resumeIndex);
    }
  }

  Future<void> _loadCastQueue({required int startIndex, required Duration playPosition}) async {
    final items = [
      for (final track in state.queue) GoogleCastQueueItem(mediaInformation: _castMediaInformation(track)),
    ];
    await GoogleCastRemoteMediaClient.instance.queueLoadItems(
      items,
      options: GoogleCastQueueLoadOptions(startIndex: startIndex, playPosition: playPosition),
    );
  }

  GoogleCastMediaInformation _castMediaInformation(AudioTrack track) {
    final metadata = GoogleCastMusicMediaMetadata(
      title: 'Ayah ${track.ayahNumberInSurah}',
      albumName: track.surahNameEnglish,
      artist: track.surahNameEnglish,
    );
    if (Platform.isIOS) {
      return GoogleCastMediaInformationIOS(
        contentId: track.globalAyahNumber.toString(),
        streamType: CastMediaStreamType.buffered,
        contentUrl: Uri.parse(track.audioUrl),
        contentType: 'audio/mpeg',
        metadata: metadata,
      );
    }
    return GoogleCastMediaInformationAndroid(
      contentId: track.globalAyahNumber.toString(),
      streamType: CastMediaStreamType.buffered,
      contentUrl: Uri.parse(track.audioUrl),
      contentType: 'audio/mpeg',
      metadata: metadata,
    );
  }

  void _onCastMediaStatus(GoggleCastMediaStatus? status) {
    if (status == null) return;
    final itemIds = GoogleCastRemoteMediaClient.instance.queueItems.map((item) => item.itemId).toList();
    final index = status.currentItemId == null ? -1 : itemIds.indexOf(status.currentItemId);
    state = state.copyWith(
      isPlaying: status.playerState == CastMediaPlayerState.playing,
      isBuffering:
          status.playerState == CastMediaPlayerState.buffering || status.playerState == CastMediaPlayerState.loading,
      duration: status.mediaInformation?.duration,
      currentIndex: index >= 0 ? index : state.currentIndex,
    );
  }

  /// Linearly ramps the player's volume over [_kFadeDuration] — used on
  /// play/pause/stop so tracks don't start or end abruptly.
  Future<void> _fadeVolume({required double from, required double to}) async {
    const steps = 12;
    final stepDuration = _kFadeDuration ~/ steps;
    for (var i = 1; i <= steps; i++) {
      await Future.delayed(stepDuration);
      await _player.setVolume(from + (to - from) * (i / steps));
    }
  }

  Future<void> seekToNext() => _player.seekToNext();

  Future<void> seekToPrevious() => _player.seekToPrevious();

  Future<void> seek(Duration position) => _player.seek(position);

  Future<void> setSpeed(double speed) async {
    await _player.setSpeed(speed);
    state = state.copyWith(speed: speed);
  }

  Future<void> setRepeatMode(RepeatMode mode) async {
    await _player.setLoopMode(mode.toLoopMode());
    state = state.copyWith(repeatMode: mode);
  }

  /// Marks the current Ayah as the start of an AB-repeat range.
  void setAbRepeatStart() {
    state = state.copyWith(abRepeatStartIndex: state.currentIndex, clearAbRepeat: false, abRepeatEndIndex: null);
  }

  /// Marks the current Ayah as the end of an AB-repeat range and begins
  /// looping between the two. No-ops if a start hasn't been set, or if the
  /// current Ayah is before it.
  void setAbRepeatEnd() {
    final start = state.abRepeatStartIndex;
    if (start == null || state.currentIndex < start) return;
    state = state.copyWith(abRepeatEndIndex: state.currentIndex);
  }

  void clearAbRepeat() {
    state = state.copyWith(clearAbRepeat: true);
  }

  /// Stops playback after [duration]. Pass `null` to cancel an active timer.
  void setSleepTimer(Duration? duration) {
    _sleepTimer?.cancel();
    if (duration == null) {
      state = state.copyWith(clearSleepTimer: true);
      return;
    }
    state = state.copyWith(sleepTimerEndAt: DateTime.now().add(duration));
    _sleepTimer = Timer(duration, () {
      togglePlayPause();
      state = state.copyWith(clearSleepTimer: true);
    });
  }
}

final audioPlayerControllerProvider = NotifierProvider<AudioPlayerController, AudioPlayerState>(
  AudioPlayerController.new,
);
