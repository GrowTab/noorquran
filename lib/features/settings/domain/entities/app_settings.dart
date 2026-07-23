import 'package:equatable/equatable.dart';

import 'app_theme_mode.dart';

/// All user-configurable reading/app preferences in one persisted record.
/// Reader/Juz Reader/Audio features read their defaults from this on
/// startup (e.g. font size, translation edition, reciter) so a change here
/// survives an app restart.
class AppSettings extends Equatable {
  final AppThemeMode themeMode;
  final double arabicFontSize;
  final double lineHeight;
  final bool showTranslation;
  final bool showVerseNumbers;
  final bool showWordMeanings;
  final String translationEdition;
  final String reciterEdition;

  const AppSettings({
    this.themeMode = AppThemeMode.system,
    this.arabicFontSize = 26,
    this.lineHeight = 1.9,
    this.showTranslation = true,
    this.showVerseNumbers = true,
    this.showWordMeanings = false,
    this.translationEdition = 'en.sahih',
    this.reciterEdition = 'ar.alafasy',
  });

  AppSettings copyWith({
    AppThemeMode? themeMode,
    double? arabicFontSize,
    double? lineHeight,
    bool? showTranslation,
    bool? showVerseNumbers,
    bool? showWordMeanings,
    String? translationEdition,
    String? reciterEdition,
  }) =>
      AppSettings(
        themeMode: themeMode ?? this.themeMode,
        arabicFontSize: arabicFontSize ?? this.arabicFontSize,
        lineHeight: lineHeight ?? this.lineHeight,
        showTranslation: showTranslation ?? this.showTranslation,
        showVerseNumbers: showVerseNumbers ?? this.showVerseNumbers,
        showWordMeanings: showWordMeanings ?? this.showWordMeanings,
        translationEdition: translationEdition ?? this.translationEdition,
        reciterEdition: reciterEdition ?? this.reciterEdition,
      );

  @override
  List<Object?> get props => [
        themeMode,
        arabicFontSize,
        lineHeight,
        showTranslation,
        showVerseNumbers,
        showWordMeanings,
        translationEdition,
        reciterEdition,
      ];
}
