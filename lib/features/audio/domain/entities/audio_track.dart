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

  const AudioTrack({
    required this.globalAyahNumber,
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.surahNameArabic,
    required this.ayahNumberInSurah,
    required this.audioUrl,
  });

  @override
  List<Object?> get props =>
      [globalAyahNumber, surahNumber, surahNameEnglish, surahNameArabic, ayahNumberInSurah, audioUrl];
}
