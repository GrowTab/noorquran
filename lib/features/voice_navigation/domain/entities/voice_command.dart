import 'package:equatable/equatable.dart';

import 'voice_locale.dart';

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
  openFeature,
  playJuz,
  freeText,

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

class VoiceCommand extends Equatable {
  final VoiceCommandType type;
  final String rawText;
  final VoiceLocale locale;

  final double confidence;

  final int? surahNumber;
  final String? surahNameQuery;
  final int? juzNumber;
  final int? pageNumber;
  final int? ayahNumber;
  final double? playbackSpeed;
  final Duration? sleepDuration;
  final String? searchQuery;
  final String? featureId;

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
    this.featureId,
  });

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
        featureId,
      ];
}
