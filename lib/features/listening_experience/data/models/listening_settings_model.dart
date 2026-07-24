import '../../domain/entities/listening_mode.dart';
import '../../domain/entities/listening_settings.dart';
import '../../domain/entities/reflection_duration.dart';

class ListeningSettingsModel extends ListeningSettings {
  const ListeningSettingsModel({
    super.mode,
    super.translationEdition,
    super.pauseBetweenArabicAndTranslationSeconds,
    super.pauseBetweenAyahsSeconds,
    super.reflectionDuration,
    super.preferredNarratorVoiceId,
  });

  factory ListeningSettingsModel.fromJson(Map<String, dynamic> json) => ListeningSettingsModel(
        mode: ListeningMode.values.firstWhere(
          (m) => m.name == json['mode'],
          orElse: () => ListeningMode.quranOnly,
        ),
        translationEdition: json['translationEdition'] as String? ?? 'en.sahih',
        pauseBetweenArabicAndTranslationSeconds: (json['pauseBetweenArabicAndTranslationSeconds'] as num?)?.toInt() ?? 1,
        pauseBetweenAyahsSeconds: (json['pauseBetweenAyahsSeconds'] as num?)?.toInt() ?? 1,
        reflectionDuration: ReflectionDuration.values.firstWhere(
          (r) => r.name == json['reflectionDuration'],
          orElse: () => ReflectionDuration.s10,
        ),
        preferredNarratorVoiceId: json['preferredNarratorVoiceId'] as String?,
      );

  factory ListeningSettingsModel.fromEntity(ListeningSettings settings) => ListeningSettingsModel(
        mode: settings.mode,
        translationEdition: settings.translationEdition,
        pauseBetweenArabicAndTranslationSeconds: settings.pauseBetweenArabicAndTranslationSeconds,
        pauseBetweenAyahsSeconds: settings.pauseBetweenAyahsSeconds,
        reflectionDuration: settings.reflectionDuration,
        preferredNarratorVoiceId: settings.preferredNarratorVoiceId,
      );

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'translationEdition': translationEdition,
        'pauseBetweenArabicAndTranslationSeconds': pauseBetweenArabicAndTranslationSeconds,
        'pauseBetweenAyahsSeconds': pauseBetweenAyahsSeconds,
        'reflectionDuration': reflectionDuration.name,
        'preferredNarratorVoiceId': preferredNarratorVoiceId,
      };
}
