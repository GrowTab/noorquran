import 'package:equatable/equatable.dart';

class AudioTrack extends Equatable {
  final int globalAyahNumber;
  final int surahNumber;
  final String surahNameEnglish;
  final String surahNameArabic;
  final int ayahNumberInSurah;
  final String audioUrl;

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
