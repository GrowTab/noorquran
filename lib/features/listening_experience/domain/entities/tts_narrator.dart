import 'package:equatable/equatable.dart';

/// A selectable on-device TTS voice used to narrate spoken translations.
///
/// [voiceName] and [locale] mirror the raw `name`/`locale` fields
/// `flutter_tts`'s `getVoices()` returns per platform, so a [TtsNarrator]
/// can be round-tripped to the `Map<String, String>` shape `setVoice()`
/// expects via [toVoiceMap].
class TtsNarrator extends Equatable {
  final String voiceName;
  final String locale;
  final String languageLabel;

  const TtsNarrator({
    required this.voiceName,
    required this.locale,
    required this.languageLabel,
  });

  Map<String, String> toVoiceMap() => {'name': voiceName, 'locale': locale};

  @override
  List<Object?> get props => [voiceName, locale, languageLabel];
}

/// Curated fallback table of well-known male system voice names per spoken
/// language, keyed by the same language-code prefix used for
/// [TranslationSpeechDataSource.speak]'s `languageCode` (e.g. `en`, `ur`,
/// `ar`). `flutter_tts`'s `getVoices()` payload doesn't reliably expose a
/// gender field across Android/iOS, so this list of common male voice
/// identifiers is used as a best-effort fallback when live device
/// enumeration can't confirm gender for the current language.
const Map<String, List<TtsNarrator>> kCuratedMaleNarrators = {
  'en': [
    TtsNarrator(voiceName: 'en-us-x-iom-local', locale: 'en-US', languageLabel: 'English (US)'),
    TtsNarrator(voiceName: 'en-us-x-iol-local', locale: 'en-US', languageLabel: 'English (US)'),
    TtsNarrator(voiceName: 'Daniel', locale: 'en-GB', languageLabel: 'English (UK)'),
    TtsNarrator(voiceName: 'Alex', locale: 'en-US', languageLabel: 'English (US)'),
    TtsNarrator(voiceName: 'Fred', locale: 'en-US', languageLabel: 'English (US)'),
    TtsNarrator(voiceName: 'Aaron', locale: 'en-US', languageLabel: 'English (US)'),
  ],
  'ur': [
    TtsNarrator(voiceName: 'ur-pk-x-urf-local', locale: 'ur-PK', languageLabel: 'Urdu'),
    TtsNarrator(voiceName: 'ur-pk-x-urm-local', locale: 'ur-PK', languageLabel: 'Urdu'),
  ],
  'ar': [
    TtsNarrator(voiceName: 'ar-xa-x-arc-local', locale: 'ar-SA', languageLabel: 'Arabic'),
    TtsNarrator(voiceName: 'Maged', locale: 'ar-SA', languageLabel: 'Arabic'),
    TtsNarrator(voiceName: 'ar-xa-x-ard-local', locale: 'ar-SA', languageLabel: 'Arabic'),
  ],
};

/// Best-effort female-voice name substrings, used to steer away from a
/// female voice when no gender field is available and the curated table
/// above has no match for the current language/platform. Not exhaustive —
/// `flutter_tts` does not guarantee gender metadata cross-platform.
const List<String> kFemaleVoiceNameHints = [
  'female',
  'samantha',
  'karen',
  'victoria',
  'susan',
  'moira',
  'tessa',
  'veena',
  'fiona',
  'zira',
  'salli',
  'joanna',
  'kendra',
  'kimberly',
  'ivy',
];
