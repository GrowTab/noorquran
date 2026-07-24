import 'package:equatable/equatable.dart';

import 'listening_mode.dart';
import 'reflection_duration.dart';

/// Global Premium Listening Experience preferences: the sequence mode, the
/// spoken-translation language, and the pauses between steps. Persisted to
/// Hive by [ListeningSettingsNotifier] and restored on every app launch.
class ListeningSettings extends Equatable {
  final ListeningMode mode;
  final String translationEdition;
  final int pauseBetweenArabicAndTranslationSeconds;
  final int pauseBetweenAyahsSeconds;
  final ReflectionDuration reflectionDuration;
  final String? preferredNarratorVoiceId;

  const ListeningSettings({
    this.mode = ListeningMode.quranOnly,
    this.translationEdition = 'en.sahih',
    this.pauseBetweenArabicAndTranslationSeconds = 1,
    this.pauseBetweenAyahsSeconds = 1,
    this.reflectionDuration = ReflectionDuration.s10,
    this.preferredNarratorVoiceId,
  });

  ListeningSettings copyWith({
    ListeningMode? mode,
    String? translationEdition,
    int? pauseBetweenArabicAndTranslationSeconds,
    int? pauseBetweenAyahsSeconds,
    ReflectionDuration? reflectionDuration,
    String? preferredNarratorVoiceId,
  }) =>
      ListeningSettings(
        mode: mode ?? this.mode,
        translationEdition: translationEdition ?? this.translationEdition,
        pauseBetweenArabicAndTranslationSeconds:
            pauseBetweenArabicAndTranslationSeconds ?? this.pauseBetweenArabicAndTranslationSeconds,
        pauseBetweenAyahsSeconds: pauseBetweenAyahsSeconds ?? this.pauseBetweenAyahsSeconds,
        reflectionDuration: reflectionDuration ?? this.reflectionDuration,
        preferredNarratorVoiceId: preferredNarratorVoiceId ?? this.preferredNarratorVoiceId,
      );

  @override
  List<Object?> get props => [
        mode,
        translationEdition,
        pauseBetweenArabicAndTranslationSeconds,
        pauseBetweenAyahsSeconds,
        reflectionDuration,
        preferredNarratorVoiceId,
      ];
}
