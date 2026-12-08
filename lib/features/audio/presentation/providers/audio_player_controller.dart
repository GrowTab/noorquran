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

import '../../../../core/constants/audio_constants.dart';
import '../../../home/domain/entities/surah_summary.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../reader/data/reader_di.dart';
import '../../../reader/presentation/providers/reader_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/audio_track.dart';
import '../../domain/entities/reciter.dart';
import '../../domain/entities/repeat_mode.dart';
import '../utils/audio_track_builder.dart';
import 'audio_player_state.dart';
import 'reciter_providers.dart';

const Duration _kFadeDuration = Duration(milliseconds: 600);
const int _kLastSurahNumber = 114;

class AudioPlayerController extends Notifier<AudioPlayerState> {
  late final AudioPlayer _player;
  Timer? _sleepTimer;
  StreamSubscription<GoogleCastSession?>? _castSessionSub;
  StreamSubscription<GoggleCastMediaStatus?>? _castMediaStatusSub;
  StreamSubscription<Duration>? _castPositionSub;

  bool _isSurahSession = false;

  // True while a caller (the Listening Experience session) is driving
  // playback ayah-by-ayah via [playSingleAndWaitCompletion] and will decide
  // what happens next itself. Without this, the natural-completion handler
  // below races the caller's next [playQueue] call: it fires `_player
  // .pause()` for every single ayah completion, and that pause can land on
  // the platform side after the *next* ayah has already started, silently
  // killing auto-advance.
  bool _externallySequenced = false;

  Map<int, int> _pageByGlobalAyah = const {};

  @override
  AudioPlayerState build() {
    _player = AudioPlayer();

    // The queue's translation text is baked in at build-time; without this,
    // changing the translation language from the main Settings screen (as
    // opposed to the selector inside Now Playing) never reaches the already
    // built queue, so playback keeps showing the old language until restart.
    ref.listen<String>(
      settingsNotifierProvider.select((settings) => settings.translationEdition),
      (previous, next) {
        if (previous != null && previous != next) {
          setTranslationEdition(next);
        }
      },
    );

    // The queue's audio URLs are baked in at build-time (one per reciter);
    // without this, picking a new reciter in Settings only takes effect the
    // next time a fresh queue is built (e.g. the next surah), leaving
    // whatever is already loaded/playing on the old reciter indefinitely.
    ref.listen<Reciter>(selectedReciterProvider, (previous, next) {
      if (previous != null && previous.edition != next.edition) {
        unawaited(_rebuildQueueForReciter(next.edition));
      }
    });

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
      if (_isSurahSession && index >= 0 && index < state.queue.length) {
        final track = state.queue[index];
        final fallbackPage = ref.read(lastReadNotifierProvider).valueOrNull?.page ?? 1;
        ref.read(lastReadNotifierProvider.notifier).updatePosition(
              surahNumber: track.surahNumber,
              surahNameArabic: track.surahNameArabic,
              surahNameEnglish: track.surahNameEnglish,
              ayahNumber: track.ayahNumberInSurah,
              page: _pageByGlobalAyah[track.globalAyahNumber] ?? fallbackPage,
            );
      }
    });

    _player.processingStateStream.listen((processingState) {
      if (processingState != ProcessingState.completed || state.isCasting) return;

      if (_isSurahSession && state.queue.isNotEmpty) {
        final finishedSurah = state.queue.first.surahNumber;
        _isSurahSession = false;
        final nextSurah = finishedSurah + 1;
        if (nextSurah <= _kLastSurahNumber) {
          unawaited(playSurah(nextSurah));
          return;
        }
      }

      // A Listening Experience session drives its own ayah-by-ayah sequence
      // and will either call playQueue again for the next ayah or stop()
      // when it's done — pausing here would race whichever of those happens
      // next.
      if (_externallySequenced) return;

      // Nothing more queued after this (single-ayah preview, end of Quran,
      // etc). `just_audio`'s `playing` flag reflects user intent, not
      // whether audio is actually still coming out of the speaker, so it
      // stays true after natural completion unless we pause explicitly —
      // without this the transport UI (play/pause icon, mini player, Now
      // Playing screen) is stuck showing "playing" forever.
      unawaited(_player.pause());
      state = state.copyWith(isPlaying: false);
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

  ConcatenatingAudioSource _buildSource(List<AudioTrack> queue) => ConcatenatingAudioSource(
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

  Future<void> playQueue(List<AudioTrack> queue, {int startIndex = 0}) async {
    state = state.copyWith(queue: queue, currentIndex: startIndex, position: Duration.zero);

    if (state.isCasting) {
      await _loadCastQueue(startIndex: startIndex, playPosition: Duration.zero);
      return;
    }

    final source = _buildSource(queue);

    await _player.setAudioSource(source, initialIndex: startIndex);
    await _player.setVolume(0);
    unawaited(_player.play().catchError((_) {}));
    await _fadeVolume(from: 0, to: 1);
  }

  Future<void> playSingleAndWaitCompletion(AudioTrack track) async {
    _isSurahSession = false;
    _externallySequenced = true;
    await playQueue([track], startIndex: 0);
    // Also stop waiting if the player is stopped/errors (idle) or the stream
    // closes, so callers are never left hanging on a failed track.
    await _player.processingStateStream.firstWhere(
      (s) => s == ProcessingState.completed || s == ProcessingState.idle,
      orElse: () => ProcessingState.idle,
    );
  }

  Future<void> playSurah(int surahNumber, {int startAyahNumber = 1}) async {
    final detail = await ref.read(surahDetailProvider(surahNumber).future);
    final reciter = ref.read(selectedReciterProvider);
    final tracks = AudioTrackBuilder.fromSurahDetail(detail, reciter.edition);
    if (tracks.isEmpty) return;

    _pageByGlobalAyah = {for (final ayah in detail.ayahs) ayah.globalNumber: ayah.page};
    _isSurahSession = true;
    _externallySequenced = false;

    unawaited(logRecentlyPlayed(
      ref,
      SurahSummary(
        number: detail.number,
        nameArabic: detail.nameArabic,
        nameEnglish: detail.nameEnglish,
        nameTranslation: detail.nameTranslation,
        revelationType: detail.revelationType,
        numberOfAyahs: detail.ayahs.length,
      ),
    ));

    final startIndex = (startAyahNumber - 1).clamp(0, tracks.length - 1);
    await playQueue(tracks, startIndex: startIndex);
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
    _isSurahSession = false;
    _externallySequenced = false;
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

  Future<void> castTo(GoogleCastDevice device) => GoogleCastSessionManager.instance.startSessionWithDevice(device);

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

  void setAbRepeatStart() {
    state = state.copyWith(abRepeatStartIndex: state.currentIndex, clearAbRepeat: false, abRepeatEndIndex: null);
  }

  void setAbRepeatEnd() {
    final start = state.abRepeatStartIndex;
    if (start == null || state.currentIndex < start) return;
    state = state.copyWith(abRepeatEndIndex: state.currentIndex);
  }

  void clearAbRepeat() {
    state = state.copyWith(clearAbRepeat: true);
  }

  Future<void> setTranslationEdition(String translationEdition) async {
    if (state.queue.isEmpty) return;

    final surahNumbers = state.queue.map((track) => track.surahNumber).toSet();
    final translationByGlobalAyah = <int, String>{};

    for (final surahNumber in surahNumbers) {
      final result = await ref.read(getSurahDetailProvider).call(
            surahNumber: surahNumber,
            translationEdition: translationEdition,
          );
      result.fold((_) {}, (detail) {
        for (final ayah in detail.ayahs) {
          translationByGlobalAyah[ayah.globalNumber] = ayah.translationText;
        }
      });
    }

    state = state.copyWith(
      queue: [
        for (final track in state.queue)
          track.copyWith(translationText: translationByGlobalAyah[track.globalAyahNumber] ?? track.translationText),
      ],
    );
  }

  /// Rebuilds the currently loaded queue's audio URLs for [reciterEdition]
  /// and reloads the player at the same track/position, so a mid-session
  /// reciter change (Settings, or anywhere else) takes effect immediately
  /// instead of only on the next fresh queue. Casting is skipped — the cast
  /// receiver has its own separate load path and isn't wired for a live URL
  /// swap here.
  Future<void> _rebuildQueueForReciter(String reciterEdition) async {
    if (state.queue.isEmpty || state.isCasting) return;

    final position = _player.position;
    final wasPlaying = _player.playing;
    final newQueue = [
      for (final track in state.queue) track.copyWith(audioUrl: AudioConstants.ayahAudioUrl(track.globalAyahNumber, reciterEdition)),
    ];
    state = state.copyWith(queue: newQueue);

    await _player.setAudioSource(_buildSource(newQueue), initialIndex: state.currentIndex, initialPosition: position);
    if (wasPlaying) unawaited(_player.play().catchError((_) {}));
  }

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
