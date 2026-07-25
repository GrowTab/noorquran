import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/core/error/failures.dart';
import 'package:noor_quran/features/audio/domain/entities/audio_track.dart';
import 'package:noor_quran/features/audio/presentation/providers/audio_player_controller.dart';
import 'package:noor_quran/features/audio/presentation/providers/audio_player_state.dart';
import 'package:noor_quran/features/listening_experience/data/listening_experience_di.dart';
import 'package:noor_quran/features/listening_experience/data/services/translation_playback_service.dart';
import 'package:noor_quran/features/listening_experience/domain/entities/listening_mode.dart';
import 'package:noor_quran/features/listening_experience/domain/entities/listening_settings.dart';
import 'package:noor_quran/features/listening_experience/domain/repositories/listening_settings_repository.dart';
import 'package:noor_quran/features/listening_experience/domain/services/translation_playback_source.dart';
import 'package:noor_quran/features/listening_experience/presentation/providers/listening_session_controller.dart';
import 'package:noor_quran/features/listening_experience/presentation/providers/listening_settings_providers.dart';
import 'package:noor_quran/features/reader/data/reader_di.dart';
import 'package:noor_quran/features/reader/domain/entities/ayah.dart';
import 'package:noor_quran/features/reader/domain/entities/surah_detail.dart';
import 'package:noor_quran/features/reader/domain/repositories/reader_repository.dart';

/// Returns different translation text for the same surah depending on which
/// edition is requested — mirrors the real alquran.cloud API, and lets the
/// test prove the session re-fetches text for the edition the user actually
/// picked in Listening Settings rather than trusting whatever was baked into
/// the queue at build time.
class _FakeReaderRepository implements ReaderRepository {
  final Map<String, String> textByEdition;
  _FakeReaderRepository(this.textByEdition);

  @override
  Future<Either<Failure, SurahDetail>> getSurahDetail({
    required int surahNumber,
    required String translationEdition,
  }) async {
    final text = textByEdition[translationEdition];
    if (text == null) return const Left(ServerFailure());
    return Right(SurahDetail(
      number: surahNumber,
      nameArabic: 'الفاتحة',
      nameEnglish: 'Al-Faatiha',
      nameTranslation: 'The Opening',
      revelationType: 'Meccan',
      ayahs: [
        Ayah(globalNumber: 1, numberInSurah: 1, arabicText: 'بسم الله', translationText: text, page: 1, juz: 1),
      ],
    ));
  }
}

class _FakeListeningSettingsRepository implements ListeningSettingsRepository {
  ListeningSettings settings;
  _FakeListeningSettingsRepository(this.settings);

  @override
  ListeningSettings getSettings() => settings;

  @override
  Future<void> saveSettings(ListeningSettings value) async {
    settings = value;
  }
}

/// Records every call made to the translation playback layer, standing in
/// for whichever concrete source (human audio or TTS) would have been
/// picked — source *selection* is covered separately in
/// translation_playback_service_test.dart. This test only needs to prove
/// the session resolves the correct live language/text and delegates them.
class _RecordingTranslationSource implements TranslationPlaybackSource {
  final List<({int globalAyahNumber, String language, String text})> played = [];

  @override
  bool supports(String language) => true;

  @override
  Future<void> play({
    required AudioTrack track,
    required String language,
    required Future<String> Function() textProvider,
  }) async {
    played.add((globalAyahNumber: track.globalAyahNumber, language: language, text: await textProvider()));
  }

  @override
  Future<void> stop() async {}
}

/// Like _RecordingTranslationSource, but `play()` blocks on a completer the
/// test controls — needed to test skip/jump behavior against an ayah that's
/// genuinely still in flight, rather than one whose play() has already
/// resolved (start() only returns once the whole queue finishes).
class _GatedTranslationSource implements TranslationPlaybackSource {
  final List<int> played = [];
  final Completer<void> _gate = Completer<void>();

  @override
  bool supports(String language) => true;

  @override
  Future<void> play({
    required AudioTrack track,
    required String language,
    required Future<String> Function() textProvider,
  }) async {
    played.add(track.globalAyahNumber);
    await _gate.future;
  }

  void release() {
    if (!_gate.isCompleted) _gate.complete();
  }

  @override
  Future<void> stop() async {}
}

/// Stands in for the real `AudioPlayerController`, which would otherwise
/// construct a real just_audio `AudioPlayer` (platform channels) as soon as
/// it's read. `jumpTo`/`skipToNext`/`skipToPrevious` always call
/// `audioPlayerControllerProvider.notifier.stop()` regardless of listening
/// mode, so this override is needed even for tests that never play Arabic.
class _FakeAudioPlayerController extends AudioPlayerController {
  final List<String> calls = [];

  @override
  AudioPlayerState build() => const AudioPlayerState();

  @override
  Future<void> stop() async {
    calls.add('stop');
  }

  @override
  Future<void> playSingleAndWaitCompletion(AudioTrack track) async {
    calls.add('play:${track.globalAyahNumber}');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  AudioTrack buildTrack({
    required String staleTranslationText,
    int globalAyahNumber = 1,
    int ayahNumberInSurah = 1,
  }) =>
      AudioTrack(
        globalAyahNumber: globalAyahNumber,
        surahNumber: 1,
        surahNameEnglish: 'Al-Faatiha',
        surahNameArabic: 'الفاتحة',
        ayahNumberInSurah: ayahNumberInSurah,
        audioUrl: 'https://example.com/$globalAyahNumber.mp3',
        arabicText: 'بسم الله',
        translationText: staleTranslationText,
      );

  test('plays the translation for the edition picked in Listening Settings, not the stale queue text', () async {
    final recorder = _RecordingTranslationSource();
    final fakeReaderRepo = _FakeReaderRepository({
      'ur.jalandhry': 'یہ صحیح اردو ترجمہ ہے',
      'en.sahih': 'This is the English translation',
    });
    final fakeListeningSettingsRepo = _FakeListeningSettingsRepository(const ListeningSettings(
      mode: ListeningMode.translationOnly,
      translationEdition: 'ur.jalandhry',
      pauseBetweenArabicAndTranslationSeconds: 0,
      pauseBetweenAyahsSeconds: 0,
    ));

    final container = ProviderContainer(overrides: [
      readerRepositoryProvider.overrideWithValue(fakeReaderRepo),
      listeningSettingsRepositoryProvider.overrideWithValue(fakeListeningSettingsRepo),
      translationPlaybackServiceProvider.overrideWithValue(TranslationPlaybackService([recorder])),
    ]);
    addTearDown(container.dispose);

    // The queue is built from the Reader screen using whatever translation
    // edition the Reader/general Settings last used (English here) — this is
    // the exact mismatch scenario from the bug report.
    final queue = [buildTrack(staleTranslationText: 'This is the English translation')];

    await container.read(listeningSessionControllerProvider.notifier).start(queue);

    expect(recorder.played, hasLength(1));
    expect(recorder.played.single.text, 'یہ صحیح اردو ترجمہ ہے');
    expect(recorder.played.single.language, 'Urdu');
  });

  test('supports switching translation language mid-session without restarting', () async {
    final recorder = _RecordingTranslationSource();
    final fakeReaderRepo = _FakeReaderRepository({
      'ur.jalandhry': 'اردو ترجمہ',
      'ar.muyassar': 'الترجمة العربية',
    });
    final fakeListeningSettingsRepo = _FakeListeningSettingsRepository(const ListeningSettings(
      mode: ListeningMode.translationOnly,
      translationEdition: 'ur.jalandhry',
      pauseBetweenArabicAndTranslationSeconds: 0,
      pauseBetweenAyahsSeconds: 0,
    ));

    final container = ProviderContainer(overrides: [
      readerRepositoryProvider.overrideWithValue(fakeReaderRepo),
      listeningSettingsRepositoryProvider.overrideWithValue(fakeListeningSettingsRepo),
      translationPlaybackServiceProvider.overrideWithValue(TranslationPlaybackService([recorder])),
    ]);
    addTearDown(container.dispose);

    final track = buildTrack(staleTranslationText: 'irrelevant baked-in text');

    await container.read(listeningSessionControllerProvider.notifier).start([track]);
    expect(recorder.played.single.text, 'اردو ترجمہ');

    // User switches the Listening Settings translation language mid-session.
    await container.read(listeningSettingsProvider.notifier).setTranslationEdition('ar.muyassar');
    await container.read(listeningSessionControllerProvider.notifier).start([track]);

    expect(recorder.played.last.text, 'الترجمة العربية');
    expect(recorder.played.last.language, 'Arabic');
  });

  test('jumpTo is a no-op when no session is active', () async {
    final fakePlayer = _FakeAudioPlayerController();
    final container = ProviderContainer(overrides: [
      audioPlayerControllerProvider.overrideWith(() => fakePlayer),
    ]);
    addTearDown(container.dispose);

    await container.read(listeningSessionControllerProvider.notifier).jumpTo(0);

    expect(container.read(listeningSessionControllerProvider).isActive, isFalse);
    expect(fakePlayer.calls, isEmpty);
  });

  test('jumpTo ignores an out-of-range index on an active session', () async {
    final source = _GatedTranslationSource();
    final fakePlayer = _FakeAudioPlayerController();
    final fakeReaderRepo = _FakeReaderRepository({'en.sahih': 'text'});
    final fakeListeningSettingsRepo = _FakeListeningSettingsRepository(const ListeningSettings(
      mode: ListeningMode.translationOnly,
      translationEdition: 'en.sahih',
      pauseBetweenArabicAndTranslationSeconds: 0,
      pauseBetweenAyahsSeconds: 0,
    ));
    final container = ProviderContainer(overrides: [
      readerRepositoryProvider.overrideWithValue(fakeReaderRepo),
      listeningSettingsRepositoryProvider.overrideWithValue(fakeListeningSettingsRepo),
      translationPlaybackServiceProvider.overrideWithValue(TranslationPlaybackService([source])),
      audioPlayerControllerProvider.overrideWith(() => fakePlayer),
    ]);
    addTearDown(container.dispose);

    final queue = [buildTrack(staleTranslationText: 'one', globalAyahNumber: 1)];
    final notifier = container.read(listeningSessionControllerProvider.notifier);
    final started = notifier.start(queue);
    await Future.delayed(Duration.zero);

    await notifier.jumpTo(-1);
    await notifier.jumpTo(5);

    expect(fakePlayer.calls, isEmpty);
    expect(container.read(listeningSessionControllerProvider).currentIndex, 0);

    source.release();
    await started;
  });

  test('skipToNext interrupts the in-flight ayah and resumes at the next index', () async {
    final source = _GatedTranslationSource();
    final fakePlayer = _FakeAudioPlayerController();
    final fakeReaderRepo = _FakeReaderRepository({'en.sahih': 'text'});
    final fakeListeningSettingsRepo = _FakeListeningSettingsRepository(const ListeningSettings(
      mode: ListeningMode.translationOnly,
      translationEdition: 'en.sahih',
      pauseBetweenArabicAndTranslationSeconds: 0,
      pauseBetweenAyahsSeconds: 0,
    ));
    final container = ProviderContainer(overrides: [
      readerRepositoryProvider.overrideWithValue(fakeReaderRepo),
      listeningSettingsRepositoryProvider.overrideWithValue(fakeListeningSettingsRepo),
      translationPlaybackServiceProvider.overrideWithValue(TranslationPlaybackService([source])),
      audioPlayerControllerProvider.overrideWith(() => fakePlayer),
    ]);
    addTearDown(container.dispose);

    final queue = [
      buildTrack(staleTranslationText: 'one', globalAyahNumber: 1, ayahNumberInSurah: 1),
      buildTrack(staleTranslationText: 'two', globalAyahNumber: 2, ayahNumberInSurah: 2),
    ];
    final notifier = container.read(listeningSessionControllerProvider.notifier);

    final firstRun = notifier.start(queue);
    await Future.delayed(Duration.zero);
    expect(source.played, [1]);

    final skip = notifier.skipToNext();
    await Future.delayed(Duration.zero);

    expect(fakePlayer.calls, contains('stop'));
    expect(source.played, [1, 2]);
    expect(container.read(listeningSessionControllerProvider).currentIndex, 1);

    source.release();
    await skip;
    await firstRun;

    // The interrupted (stale) run must not have played anything beyond
    // ayah 1 once it unblocked.
    expect(source.played, [1, 2]);
  });
}
