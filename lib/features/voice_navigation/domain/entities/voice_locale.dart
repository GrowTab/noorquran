/// Spoken languages the parser and speech/TTS engines understand. New
/// languages are added here plus a matching phrase table in
/// `parse_voice_command.dart` — nothing else in the module needs to change.
enum VoiceLocale {
  en,
  ar,
  ur;

  /// Locale id passed to `speech_to_text`'s `listen(localeId: ...)`.
  String get speechLocaleId => switch (this) {
        VoiceLocale.en => 'en_US',
        VoiceLocale.ar => 'ar_SA',
        VoiceLocale.ur => 'ur_PK',
      };

  /// Language code passed to `flutter_tts`'s `setLanguage(...)`.
  String get ttsLanguageCode => switch (this) {
        VoiceLocale.en => 'en-US',
        VoiceLocale.ar => 'ar-SA',
        VoiceLocale.ur => 'ur-PK',
      };

  String get displayName => switch (this) {
        VoiceLocale.en => 'English',
        VoiceLocale.ar => 'العربية',
        VoiceLocale.ur => 'اردو',
      };
}
