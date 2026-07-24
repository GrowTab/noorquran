import 'package:equatable/equatable.dart';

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
