import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../audio/domain/entities/repeat_mode.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../audio/presentation/providers/reciter_providers.dart';
import '../../../audio/presentation/utils/audio_track_builder.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../juz/presentation/providers/juz_providers.dart';
import '../../../reader/presentation/providers/reader_providers.dart';
import '../../../search/data/search_di.dart';
import '../../../search/presentation/providers/search_providers.dart';
import '../../../settings/domain/entities/app_theme_mode.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../surah/presentation/providers/surah_providers.dart';
import '../../data/voice_navigation_di.dart';
import '../../domain/entities/recognized_command_result.dart';
import '../../domain/entities/voice_command.dart';
import '../../domain/entities/voice_locale.dart';

class VoiceCommandExecutor {
  const VoiceCommandExecutor();

  Future<RecognizedCommandResult> execute(VoiceCommand command, {required BuildContext context, required WidgetRef ref}) async {
    switch (command.type) {
      case VoiceCommandType.openHome:
        context.goHome();
        return const RecognizedCommandResult(success: true, message: 'Opening Home.');
      case VoiceCommandType.openQuran:
        context.goQuran();
        return const RecognizedCommandResult(success: true, message: 'Opening Quran.');
      case VoiceCommandType.openReader:
        final lastRead = ref.read(lastReadNotifierProvider).valueOrNull;
        context.pushSurah(lastRead?.surahNumber ?? 1, ayahNumber: lastRead?.ayahNumber);
        return const RecognizedCommandResult(success: true, message: 'Opening the Reader.');
      case VoiceCommandType.openSearch:
        context.goSearch();
        return const RecognizedCommandResult(success: true, message: 'Opening Search.');
      case VoiceCommandType.openBookmarksScreen:
        context.goBookmarksTab();
        return const RecognizedCommandResult(success: true, message: 'Opening Bookmarks.');
      case VoiceCommandType.openDownloads:
        context.pushDownloads();
        return const RecognizedCommandResult(success: true, message: 'Opening Downloads.');
      case VoiceCommandType.openSettingsScreen:
        context.goSettingsTab();
        return const RecognizedCommandResult(success: true, message: 'Opening Settings.');
      case VoiceCommandType.openPrayerTimes:
        context.pushPrayerTimes();
        return const RecognizedCommandResult(success: true, message: 'Opening Prayer Times.');
      case VoiceCommandType.openQibla:
        context.pushQibla();
        return const RecognizedCommandResult(success: true, message: 'Opening Qibla.');
      case VoiceCommandType.openLearnQuran:
        context.pushLearnQuranHome();
        return const RecognizedCommandResult(success: true, message: 'Opening Learn Quran.');

      case VoiceCommandType.openSurah:
        return _openSurah(command, context, ref);
      case VoiceCommandType.openJuz:
        return _openJuz(command, context);
      case VoiceCommandType.openPage:
        return _openPage(command, context, ref);
      case VoiceCommandType.openAyah:
        return _openAyah(command, context, ref);
      case VoiceCommandType.openFeature:
        return _openFeature(command.featureId, context, ref);
      case VoiceCommandType.playJuz:
        return _playJuz(command, ref);
      case VoiceCommandType.freeText:
        return _freeText(command, context, ref);

      case VoiceCommandType.play:
        return _play(command, context, ref);
      case VoiceCommandType.pause:
        return _pause(ref);
      case VoiceCommandType.resume:
        return _resume(ref);
      case VoiceCommandType.stop:
        await ref.read(audioPlayerControllerProvider.notifier).stop();
        return const RecognizedCommandResult(success: true, message: 'Playback stopped.');
      case VoiceCommandType.nextAyah:
        return _requireQueue(ref, message: 'Playing next Ayah.', action: (c) => c.seekToNext());
      case VoiceCommandType.previousAyah:
        return _requireQueue(ref, message: 'Playing previous Ayah.', action: (c) => c.seekToPrevious());
      case VoiceCommandType.repeatAyah:
        await ref.read(audioPlayerControllerProvider.notifier).setRepeatMode(RepeatMode.repeatAyah);
        return const RecognizedCommandResult(success: true, message: 'Repeating this Ayah.');
      case VoiceCommandType.repeatSurah:
        await ref.read(audioPlayerControllerProvider.notifier).setRepeatMode(RepeatMode.repeatSurah);
        return const RecognizedCommandResult(success: true, message: 'Repeating this Surah.');
      case VoiceCommandType.setPlaybackSpeed:
        return _setPlaybackSpeed(command, ref);
      case VoiceCommandType.setSleepTimer:
        return _setSleepTimer(command, ref);

      case VoiceCommandType.bookmarkVerse:
        return _bookmarkVerse(ref);
      case VoiceCommandType.removeBookmark:
        return _removeBookmark(ref);
      case VoiceCommandType.favoriteSurah:
        return _favoriteSurah(command, ref);

      case VoiceCommandType.searchArabic:
      case VoiceCommandType.searchTranslation:
      case VoiceCommandType.searchTopic:
        return _search(command, context, ref);

      case VoiceCommandType.increaseFont:
        _adjustFont(ref, 2);
        return const RecognizedCommandResult(success: true, message: 'Font size increased.');
      case VoiceCommandType.decreaseFont:
        _adjustFont(ref, -2);
        return const RecognizedCommandResult(success: true, message: 'Font size decreased.');
      case VoiceCommandType.nightMode:
        await ref.read(settingsNotifierProvider.notifier).setThemeMode(AppThemeMode.dark);
        return const RecognizedCommandResult(success: true, message: 'Dark mode enabled.');
      case VoiceCommandType.lightMode:
        await ref.read(settingsNotifierProvider.notifier).setThemeMode(AppThemeMode.light);
        return const RecognizedCommandResult(success: true, message: 'Light mode enabled.');
      case VoiceCommandType.scrollMode:
        return const RecognizedCommandResult.unsupported('Scroll mode is already the active reading mode.');
      case VoiceCommandType.pageViewMode:
        return const RecognizedCommandResult.unsupported("Page view isn't available yet.");

      case VoiceCommandType.goBack:
        if (context.mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
          return const RecognizedCommandResult(success: true, message: 'Going back.');
        }
        return const RecognizedCommandResult.unsupported("There's nothing to go back to.");
      case VoiceCommandType.returnHome:
        context.goHome();
        return const RecognizedCommandResult(success: true, message: 'Returning to Home.');

      case VoiceCommandType.downloadSurah:
        context.pushDownloads();
        return const RecognizedCommandResult(
          success: true,
          message: "Downloading a single Surah isn't available yet — opening Downloads, where you can download "
              'the entire Quran for offline use.',
        );

      case VoiceCommandType.unknown:
        return const RecognizedCommandResult.unsupported("I didn't understand that. Please try again.");
    }
  }

  Future<RecognizedCommandResult> _playJuz(VoiceCommand command, WidgetRef ref) async {
    final juzNumber = command.juzNumber;
    if (juzNumber == null || juzNumber < 1 || juzNumber > 30) {
      return const RecognizedCommandResult.unsupported('Please say a Juz number between 1 and 30.');
    }
    final detail = await ref.read(juzDetailProvider(juzNumber).future);
    final reciter = ref.read(selectedReciterProvider);
    final queue = AudioTrackBuilder.fromJuzDetail(detail, reciter.edition);
    if (queue.isEmpty) return const RecognizedCommandResult.unsupported("I couldn't load that Juz.");
    await ref.read(audioPlayerControllerProvider.notifier).playQueue(queue);
    return RecognizedCommandResult(success: true, message: 'Playing Juz $juzNumber.');
  }

  /// Anything that was not a known command: open it if it names a Surah,
  /// otherwise search the Quran for what was said.
  Future<RecognizedCommandResult> _freeText(VoiceCommand command, BuildContext context, WidgetRef ref) async {
    final query = command.searchQuery;
    if (query == null || query.isEmpty) {
      return const RecognizedCommandResult.unsupported("I didn't understand that. Please try again.");
    }
    if (query.length >= 3) {
      final matches = ref.read(getSurahQuickMatchesProvider).call(query);
      if (matches.isNotEmpty) {
        if (!context.mounted) return const RecognizedCommandResult.unsupported('Please try again.');
        context.pushSurah(matches.first.number);
        return RecognizedCommandResult(success: true, message: 'Opening ${matches.first.nameEnglish}.');
      }
    }
    if (!context.mounted) return const RecognizedCommandResult.unsupported('Please try again.');
    ref.read(searchQueryProvider.notifier).state = query;
    ref.read(searchModeProvider.notifier).state =
        command.locale == VoiceLocale.ar ? SearchMode.arabic : SearchMode.translation;
    context.goSearch();
    return RecognizedCommandResult(success: true, message: 'Searching for $query.');
  }

  RecognizedCommandResult _openFeature(String? id, BuildContext context, WidgetRef ref) {
    if (id == null) return const RecognizedCommandResult.unsupported("I didn't understand that. Please try again.");
    if (!context.mounted) return const RecognizedCommandResult.unsupported('Please try again.');

    String? label;
    switch (id) {
      case 'continueReading':
        final lastRead = ref.read(lastReadNotifierProvider).valueOrNull;
        context.pushSurah(lastRead?.surahNumber ?? 1, ayahNumber: lastRead?.ayahNumber);
        label = 'Continuing where you left off.';
      case 'hifz': context.pushHifz(); label = 'Opening Hifz.';
      case 'tasbih': context.pushTasbih(); label = 'Opening Tasbeeh.';
      case 'azkarMorning': context.pushAzkar('morning'); label = 'Opening Morning Azkar.';
      case 'azkarEvening': context.pushAzkar('evening'); label = 'Opening Evening Azkar.';
      case 'azkarDaily': context.pushAzkar('dailyDua'); label = 'Opening Daily Duas.';
      case 'duaMoments': context.pushDuaMoments(); label = 'Opening Dua of the Moment.';
      case 'zakat': context.pushZakat(); label = 'Opening Zakat.';
      case 'calendar': context.pushIslamicCalendar(); label = 'Opening the Islamic Calendar.';
      case 'jumuah': context.pushJumuah(); label = 'Opening Jumuah.';
      case 'recitationChecker': context.pushRecitationChecker(); label = 'Opening the Recitation Checker.';
      case 'arQibla': context.pushArQibla(); label = 'Opening AR Qibla.';
      case 'mosques': context.pushNearbyMosques(); label = 'Opening nearby mosques.';
      case 'names': context.pushDivineNames(); label = 'Opening the Names of Allah.';
      case 'tools': context.pushIslamicTools(); label = 'Opening Islamic Tools.';
      case 'achievements': context.pushAchievements(); label = 'Opening Achievements.';
      case 'topics': context.pushTopics(); label = 'Opening Topics.';
      case 'prayerSettings': context.pushPrayerSettings(); label = 'Opening Prayer Settings.';
      case 'prayerCalendar': context.pushPrayerCalendar(); label = 'Opening the Prayer Calendar.';
      case 'prayerLocation': context.pushPrayerLocation(); label = 'Opening Prayer Location.';
      case 'quranIndex': context.pushQuranIndex(); label = 'Opening the Quran Index.';
      case 'rootWords': context.pushRootWords(); label = 'Opening Root Words.';
      case 'readingProgress': context.pushReadingProgress(); label = 'Opening Reading Progress.';
      case 'notes': context.pushNotes(); label = 'Opening Notes.';
      case 'favorites': context.pushAllFavorites(); label = 'Opening Favorites.';
      case 'collections': context.pushCollections(); label = 'Opening Collections.';
      case 'juzList': context.pushJuzList(); label = 'Opening the Juz list.';
      case 'library': context.goLibrary(); label = 'Opening the Library.';
      case 'hadith': context.pushHadithCollections(); label = 'Opening Hadith.';
      case 'tajweed': context.pushLearnQuranTajweed(); label = 'Opening Tajweed.';
      case 'alphabet': context.pushLearnQuranAlphabet(); label = 'Opening the Arabic Alphabet.';
      case 'harakat': context.pushLearnQuranHarakat(); label = 'Opening Harakat.';
      case 'letterShapes': context.pushLearnQuranLetterShapes(); label = 'Opening Letter Shapes.';
      case 'joiningLetters': context.pushLearnQuranJoiningLetters(); label = 'Opening Joining Letters.';
      case 'pronunciation': context.pushLearnQuranPronunciation(); label = 'Opening Pronunciation.';
      case 'learnReading': context.pushLearnQuranReading(); label = 'Opening Reading Practice.';
      case 'learnSurahs': context.pushLearnQuranSurahs(); label = 'Opening Short Surahs.';
      case 'practice': context.pushLearnQuranPractice(); label = 'Opening Practice.';
      case 'dailyLessons': context.pushLearnQuranDailyLessons(); label = 'Opening Daily Lessons.';
      case 'quiz': context.pushLearnQuranQuiz(); label = 'Opening the Quiz.';
      case 'listeningSettings': context.pushListeningExperienceSettings(); label = 'Opening Listening Settings.';
    }
    if (label == null) return const RecognizedCommandResult.unsupported("I can't open that yet.");
    return RecognizedCommandResult(success: true, message: label);
  }

  int? _resolveSurahNumber(VoiceCommand command, WidgetRef ref) {
    if (command.surahNumber != null) return command.surahNumber;
    final query = command.surahNameQuery;
    if (query == null || query.isEmpty) return null;
    final matches = ref.read(getSurahQuickMatchesProvider).call(query);
    return matches.isEmpty ? null : matches.first.number;
  }

  Future<RecognizedCommandResult> _openSurah(VoiceCommand command, BuildContext context, WidgetRef ref) async {
    final surahNumber = _resolveSurahNumber(command, ref);
    if (surahNumber == null || surahNumber < 1 || surahNumber > 114) {
      return RecognizedCommandResult(
        success: false,
        message: "I couldn't find that Surah.",
        suggestions: _surahSuggestions(command, ref),
      );
    }
    context.pushSurah(surahNumber);
    return const RecognizedCommandResult(success: true, message: 'Opening the Surah.');
  }

  List<String> _surahSuggestions(VoiceCommand command, WidgetRef ref) {
    final query = command.surahNameQuery;
    if (query == null || query.isEmpty) return const [];
    return ref.read(getSurahQuickMatchesProvider).call(query).take(3).map((m) => m.nameEnglish).toList();
  }

  RecognizedCommandResult _openJuz(VoiceCommand command, BuildContext context) {
    final juzNumber = command.juzNumber;
    if (juzNumber == null || juzNumber < 1 || juzNumber > 30) {
      return const RecognizedCommandResult.unsupported('Please say a Juz number between 1 and 30.');
    }
    context.pushJuz(juzNumber);
    return RecognizedCommandResult(success: true, message: 'Navigating to Juz $juzNumber.');
  }

  Future<RecognizedCommandResult> _openPage(VoiceCommand command, BuildContext context, WidgetRef ref) async {
    final pageNumber = command.pageNumber;
    if (pageNumber == null) {
      return const RecognizedCommandResult.unsupported('Please say a page number between 1 and 604.');
    }
    final juzNumber = ref.read(resolvePageToLocationProvider).call(pageNumber);
    if (juzNumber == null) {
      return const RecognizedCommandResult.unsupported('Please say a page number between 1 and 604.');
    }
    context.pushJuz(juzNumber);
    return RecognizedCommandResult(success: true, message: 'Navigating to page $pageNumber.');
  }

  Future<RecognizedCommandResult> _openAyah(VoiceCommand command, BuildContext context, WidgetRef ref) async {
    final ayahNumber = command.ayahNumber;
    if (ayahNumber == null) {
      return const RecognizedCommandResult.unsupported(
        'Please specify an Ayah number, for example "Open Surah Yasin Ayah 5".',
      );
    }
    final surahNumber = _resolveSurahNumber(command, ref) ?? ref.read(audioPlayerControllerProvider).currentTrack?.surahNumber;
    if (surahNumber == null) {
      return const RecognizedCommandResult.unsupported(
        'Please specify a Surah too, for example "Open Surah Yasin Ayah 5".',
      );
    }
    context.pushSurah(surahNumber, ayahNumber: ayahNumber);
    return RecognizedCommandResult(success: true, message: 'Navigating to Ayah $ayahNumber.');
  }

  Future<RecognizedCommandResult> _play(VoiceCommand command, BuildContext context, WidgetRef ref) async {
    final surahNumber = _resolveSurahNumber(command, ref);
    final controller = ref.read(audioPlayerControllerProvider.notifier);

    if (surahNumber == null) {
      if (command.ayahNumber != null) {
        final currentTrack = ref.read(audioPlayerControllerProvider).currentTrack;
        if (currentTrack == null) {
          return const RecognizedCommandResult.unsupported(
            'Please specify which Surah, for example "Play Surah Yasin Ayah 25".',
          );
        }
        return _playSurah(currentTrack.surahNumber, ref, ayahNumber: command.ayahNumber);
      }
      if (ref.read(audioPlayerControllerProvider).hasQueue) {
        await controller.togglePlayPause();
        return const RecognizedCommandResult(success: true, message: 'Playing.');
      }
      return const RecognizedCommandResult.unsupported('Please specify what to play, for example "Play Surah Yasin".');
    }

    return _playSurah(surahNumber, ref, ayahNumber: command.ayahNumber);
  }

  Future<RecognizedCommandResult> _playSurah(int surahNumber, WidgetRef ref, {int? ayahNumber}) async {
    if (surahNumber < 1 || surahNumber > 114) {
      return const RecognizedCommandResult.unsupported("I couldn't find that Surah.");
    }
    final detail = await ref.read(surahDetailProvider(surahNumber).future);
    final reciter = ref.read(selectedReciterProvider);
    final queue = AudioTrackBuilder.fromSurahDetail(detail, reciter.edition);

    final startIndex = ayahNumber == null ? 0 : (ayahNumber - 1).clamp(0, queue.length - 1);
    await ref.read(audioPlayerControllerProvider.notifier).playQueue(queue, startIndex: startIndex);

    return RecognizedCommandResult(
      success: true,
      message: ayahNumber == null ? 'Playing ${detail.nameEnglish}.' : 'Playing Ayah $ayahNumber of ${detail.nameEnglish}.',
    );
  }

  Future<RecognizedCommandResult> _pause(WidgetRef ref) async {
    final playerState = ref.read(audioPlayerControllerProvider);
    if (!playerState.hasQueue) return const RecognizedCommandResult.unsupported('Nothing is playing.');
    if (playerState.isPlaying) {
      await ref.read(audioPlayerControllerProvider.notifier).togglePlayPause();
    }
    return const RecognizedCommandResult(success: true, message: 'Paused.');
  }

  Future<RecognizedCommandResult> _resume(WidgetRef ref) async {
    final playerState = ref.read(audioPlayerControllerProvider);
    if (!playerState.hasQueue) return const RecognizedCommandResult.unsupported('Nothing to resume.');
    if (!playerState.isPlaying) {
      await ref.read(audioPlayerControllerProvider.notifier).togglePlayPause();
    }
    return const RecognizedCommandResult(success: true, message: 'Resuming playback.');
  }

  Future<RecognizedCommandResult> _requireQueue(
    WidgetRef ref, {
    required String message,
    required Future<void> Function(AudioPlayerController controller) action,
  }) async {
    if (!ref.read(audioPlayerControllerProvider).hasQueue) {
      return const RecognizedCommandResult.unsupported('Nothing is playing.');
    }
    await action(ref.read(audioPlayerControllerProvider.notifier));
    return RecognizedCommandResult(success: true, message: message);
  }

  RecognizedCommandResult _setPlaybackSpeed(VoiceCommand command, WidgetRef ref) {
    final speed = command.playbackSpeed;
    if (speed == null) return const RecognizedCommandResult.unsupported('Please specify a playback speed.');
    final clamped = speed.clamp(0.5, 2.0);
    ref.read(audioPlayerControllerProvider.notifier).setSpeed(clamped);
    return RecognizedCommandResult(success: true, message: 'Playback speed set to ${clamped}x.');
  }

  RecognizedCommandResult _setSleepTimer(VoiceCommand command, WidgetRef ref) {
    final duration = command.sleepDuration;
    if (duration == null) return const RecognizedCommandResult.unsupported('Please specify how many minutes.');
    ref.read(audioPlayerControllerProvider.notifier).setSleepTimer(duration);
    return RecognizedCommandResult(success: true, message: 'Sleep timer set for ${duration.inMinutes} minutes.');
  }

  Future<RecognizedCommandResult> _bookmarkVerse(WidgetRef ref) async {
    final currentTrack = ref.read(audioPlayerControllerProvider).currentTrack;
    if (currentTrack == null) {
      return const RecognizedCommandResult.unsupported('No Ayah is currently open to bookmark.');
    }
    if (ref.read(isBookmarkedProvider(currentTrack.globalAyahNumber))) {
      return const RecognizedCommandResult(success: true, message: 'This Ayah is already bookmarked.');
    }

    final detail = await ref.read(surahDetailProvider(currentTrack.surahNumber).future);
    final ayah = detail.ayahs.firstWhereOrNull((a) => a.numberInSurah == currentTrack.ayahNumberInSurah);
    if (ayah == null) {
      return const RecognizedCommandResult.unsupported('Could not find the current Ayah.');
    }

    await ref.read(bookmarksNotifierProvider.notifier).toggle(
          BookmarkedAyah(
            globalAyahNumber: ayah.globalNumber,
            surahNumber: currentTrack.surahNumber,
            surahNameEnglish: currentTrack.surahNameEnglish,
            surahNameArabic: currentTrack.surahNameArabic,
            ayahNumberInSurah: ayah.numberInSurah,
            arabicText: ayah.arabicText,
            translationText: ayah.translationText,
            createdAt: DateTime.now(),
          ),
        );
    return const RecognizedCommandResult(success: true, message: 'Bookmark added.');
  }

  Future<RecognizedCommandResult> _removeBookmark(WidgetRef ref) async {
    final currentTrack = ref.read(audioPlayerControllerProvider).currentTrack;
    if (currentTrack == null) {
      return const RecognizedCommandResult.unsupported('No Ayah is currently open.');
    }
    if (!ref.read(isBookmarkedProvider(currentTrack.globalAyahNumber))) {
      return const RecognizedCommandResult(success: true, message: "This Ayah isn't bookmarked.");
    }

    final detail = await ref.read(surahDetailProvider(currentTrack.surahNumber).future);
    final ayah = detail.ayahs.firstWhereOrNull((a) => a.numberInSurah == currentTrack.ayahNumberInSurah);
    if (ayah == null) {
      return const RecognizedCommandResult.unsupported('Could not find the current Ayah.');
    }

    await ref.read(bookmarksNotifierProvider.notifier).toggle(
          BookmarkedAyah(
            globalAyahNumber: ayah.globalNumber,
            surahNumber: currentTrack.surahNumber,
            surahNameEnglish: currentTrack.surahNameEnglish,
            surahNameArabic: currentTrack.surahNameArabic,
            ayahNumberInSurah: ayah.numberInSurah,
            arabicText: ayah.arabicText,
            translationText: ayah.translationText,
            createdAt: DateTime.now(),
          ),
        );
    return const RecognizedCommandResult(success: true, message: 'Bookmark removed.');
  }

  Future<RecognizedCommandResult> _favoriteSurah(VoiceCommand command, WidgetRef ref) async {
    var surahNumber = _resolveSurahNumber(command, ref);
    surahNumber ??= ref.read(audioPlayerControllerProvider).currentTrack?.surahNumber;
    if (surahNumber == null) {
      return const RecognizedCommandResult.unsupported('Please specify which Surah, for example "Favorite Surah Yasin".');
    }
    await ref.read(surahListNotifierProvider.notifier).toggleFavorite(surahNumber);
    return const RecognizedCommandResult(success: true, message: 'Surah added to favorites.');
  }

  RecognizedCommandResult _search(VoiceCommand command, BuildContext context, WidgetRef ref) {
    final query = command.searchQuery;
    if (query == null || query.isEmpty) {
      return const RecognizedCommandResult.unsupported('Please specify what to search for.');
    }
    ref.read(searchQueryProvider.notifier).state = query;
    ref.read(searchModeProvider.notifier).state =
        command.type == VoiceCommandType.searchArabic ? SearchMode.arabic : SearchMode.translation;
    context.goSearch();
    return RecognizedCommandResult(success: true, message: 'Searching for $query.');
  }

  void _adjustFont(WidgetRef ref, double delta) {
    final current = ref.read(readerFontSizeProvider);
    ref.read(settingsNotifierProvider.notifier).setArabicFontSize((current + delta).clamp(16, 40));
  }
}
