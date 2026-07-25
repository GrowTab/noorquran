import 'package:dartz/dartz.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/core/error/failures.dart';
import 'package:noor_quran/features/audio/domain/entities/audio_track.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  AudioTrack buildTrack({required String staleTranslationText}) => AudioTrack(
        globalAyahNumber: 1,
        surahNumber: 1,
        surahNameEnglish: 'Al-Faatiha',
        surahNameArabic: 'الفاتحة',
        ayahNumberInSurah: 1,
        audioUrl: 'https://example.com/1.mp3',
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
}
