
enum VoiceLocale {
  en,
  ar,
  ur;

  String get speechLocaleId => switch (this) {
        VoiceLocale.en => 'en_US',
        VoiceLocale.ar => 'ar_SA',
        VoiceLocale.ur => 'ur_PK',
      };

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
