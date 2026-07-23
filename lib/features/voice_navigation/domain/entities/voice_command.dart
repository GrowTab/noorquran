import 'package:equatable/equatable.dart';

import 'voice_locale.dart';

/// Every distinct action a spoken command can trigger. Grouped roughly by
/// the spec's "Supported Commands" sections (Navigation, Surah, Juz, Page,
/// Ayah, Playback, Bookmarks, Search, Reading/Settings).
enum VoiceCommandType {
  openHome,
  openQuran,
  openReader,
  openSearch,
  openBookmarksScreen,
  openDownloads,
  openSettingsScreen,
  openPrayerTimes,
  openQibla,
  openLearnQuran,

  openSurah,
  openJuz,
  openPage,
  openAyah,

  play,
  pause,
  resume,
  stop,
  nextAyah,
  previousAyah,
  repeatAyah,
  repeatSurah,
  setPlaybackSpeed,
  setSleepTimer,

  bookmarkVerse,
  removeBookmark,
  favoriteSurah,
  downloadSurah,

  searchArabic,
  searchTranslation,
  searchTopic,

  increaseFont,
  decreaseFont,
  nightMode,
  lightMode,
  scrollMode,
  pageViewMode,

  goBack,
  returnHome,

  unknown,
}

/// A single parsed spoken command: the recognized intent plus whatever
/// entities (surah number/name, ayah number, etc.) were extracted from the
/// raw text. Kept flat and typed (rather than a `Map<String, dynamic>`) so
/// the executor and tests can rely on the compiler to catch mismatches.
class VoiceCommand extends Equatable {
  final VoiceCommandType type;
  final String rawText;
  final VoiceLocale locale;

  /// Combined confidence (0.0-1.0) that this is the correct interpretation
  /// of [rawText] — see `ParseVoiceCommand` for how it's derived.
  final double confidence;

  final int? surahNumber;
  final String? surahNameQuery;
  final int? juzNumber;
  final int? pageNumber;
  final int? ayahNumber;
  final double? playbackSpeed;
  final Duration? sleepDuration;
  final String? searchQuery;

  const VoiceCommand({
    required this.type,
    required this.rawText,
    required this.locale,
    this.confidence = 1.0,
    this.surahNumber,
    this.surahNameQuery,
    this.juzNumber,
    this.pageNumber,
    this.ayahNumber,
    this.playbackSpeed,
    this.sleepDuration,
    this.searchQuery,
  });

  /// A command is only actionable once its confidence clears this bar;
  /// below it, the caller should offer "Did you mean..." suggestions
  /// instead of executing anything.
  static const double confidenceThreshold = 0.55;

  bool get isConfident => type != VoiceCommandType.unknown && confidence >= confidenceThreshold;

  @override
  List<Object?> get props => [
        type,
        rawText,
        locale,
        confidence,
        surahNumber,
        surahNameQuery,
        juzNumber,
        pageNumber,
        ayahNumber,
        playbackSpeed,
        sleepDuration,
        searchQuery,
      ];
}
