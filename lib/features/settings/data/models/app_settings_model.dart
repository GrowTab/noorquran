import '../../domain/entities/app_settings.dart';
import '../../domain/entities/app_theme_mode.dart';

class AppSettingsModel extends AppSettings {
  const AppSettingsModel({
    super.themeMode,
    super.arabicFontSize,
    super.lineHeight,
    super.showTranslation,
    super.showVerseNumbers,
    super.showWordMeanings,
    super.translationEdition,
    super.reciterEdition,
    super.userName,
    super.profileImagePath,
    super.nameSetupPromptShown,
  });

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) => AppSettingsModel(
        themeMode: AppThemeMode.values.firstWhere(
          (m) => m.name == json['themeMode'],
          orElse: () => AppThemeMode.system,
        ),
        arabicFontSize: (json['arabicFontSize'] as num?)?.toDouble() ?? 26,
        lineHeight: (json['lineHeight'] as num?)?.toDouble() ?? 1.9,
        showTranslation: json['showTranslation'] as bool? ?? true,
        showVerseNumbers: json['showVerseNumbers'] as bool? ?? true,
        showWordMeanings: json['showWordMeanings'] as bool? ?? false,
        translationEdition: json['translationEdition'] as String? ?? 'en.sahih',
        reciterEdition: json['reciterEdition'] as String? ?? 'ar.alafasy',
        userName: json['userName'] as String? ?? '',
        profileImagePath: json['profileImagePath'] as String?,
        nameSetupPromptShown: json['nameSetupPromptShown'] as bool? ?? false,
      );

  factory AppSettingsModel.fromEntity(AppSettings settings) => AppSettingsModel(
        themeMode: settings.themeMode,
        arabicFontSize: settings.arabicFontSize,
        lineHeight: settings.lineHeight,
        showTranslation: settings.showTranslation,
        showVerseNumbers: settings.showVerseNumbers,
        showWordMeanings: settings.showWordMeanings,
        translationEdition: settings.translationEdition,
        reciterEdition: settings.reciterEdition,
        userName: settings.userName,
        profileImagePath: settings.profileImagePath,
        nameSetupPromptShown: settings.nameSetupPromptShown,
      );

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'arabicFontSize': arabicFontSize,
        'lineHeight': lineHeight,
        'showTranslation': showTranslation,
        'showVerseNumbers': showVerseNumbers,
        'showWordMeanings': showWordMeanings,
        'translationEdition': translationEdition,
        'reciterEdition': reciterEdition,
        'userName': userName,
        'profileImagePath': profileImagePath,
        'nameSetupPromptShown': nameSetupPromptShown,
      };
}
