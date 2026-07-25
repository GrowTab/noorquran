import 'package:equatable/equatable.dart';

class AudioTrack extends Equatable {
  final int globalAyahNumber;
  final int surahNumber;
  final String surahNameEnglish;
  final String surahNameArabic;
  final int ayahNumberInSurah;
  final String audioUrl;

  final String arabicText;
  final String translationText;

  const AudioTrack({
    required this.globalAyahNumber,
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.surahNameArabic,
    required this.ayahNumberInSurah,
    required this.audioUrl,
    this.arabicText = '',
    this.translationText = '',
  });

  AudioTrack copyWith({String? arabicText, String? translationText}) => AudioTrack(
        globalAyahNumber: globalAyahNumber,
        surahNumber: surahNumber,
        surahNameEnglish: surahNameEnglish,
        surahNameArabic: surahNameArabic,
        ayahNumberInSurah: ayahNumberInSurah,
        audioUrl: audioUrl,
        arabicText: arabicText ?? this.arabicText,
        translationText: translationText ?? this.translationText,
      );

  @override
  List<Object?> get props => [
        globalAyahNumber,
        surahNumber,
        surahNameEnglish,
        surahNameArabic,
        ayahNumberInSurah,
        audioUrl,
        arabicText,
        translationText,
      ];
}
