import 'package:equatable/equatable.dart';

/// One playable unit in the Audio player's queue: a single Ayah's
/// recitation, tagged with enough context (Surah/Ayah numbers, names) to
/// drive the Now Playing screen and auto-highlight/auto-scroll in the
/// Reader.
class AudioTrack extends Equatable {
  final int globalAyahNumber;
  final int surahNumber;
  final String surahNameEnglish;
  final String surahNameArabic;
  final int ayahNumberInSurah;
  final String audioUrl;

  /// The Ayah's translation text, used to speak it aloud in
  /// translation-driven [ListeningMode]s. Empty when the queue was built
  /// without a translation loaded.
  final String translationText;

  const AudioTrack({
    required this.globalAyahNumber,
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.surahNameArabic,
    required this.ayahNumberInSurah,
    required this.audioUrl,
    this.translationText = '',
  });

  @override
  List<Object?> get props =>
      [globalAyahNumber, surahNumber, surahNameEnglish, surahNameArabic, ayahNumberInSurah, audioUrl, translationText];
}
