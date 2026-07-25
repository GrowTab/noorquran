import 'package:equatable/equatable.dart';

class TtsNarrator extends Equatable {
  final String voiceName;
  final String locale;

  const TtsNarrator({required this.voiceName, required this.locale});

  Map<String, String> toVoiceMap() => {'name': voiceName, 'locale': locale};

  @override
  List<Object?> get props => [voiceName, locale];
}

/// Highest-quality male voices to prefer per language, checked in order
/// against what the device actually reports as available. Falls back to any
/// non-female-sounding voice, then finally the OS default, if none match.
const Map<String, List<TtsNarrator>> kCuratedMaleNarrators = {
  'en': [
    TtsNarrator(voiceName: 'en-us-x-iom-local', locale: 'en-US'),
    TtsNarrator(voiceName: 'en-us-x-iol-local', locale: 'en-US'),
    TtsNarrator(voiceName: 'Daniel', locale: 'en-GB'),
    TtsNarrator(voiceName: 'Alex', locale: 'en-US'),
    TtsNarrator(voiceName: 'Fred', locale: 'en-US'),
    TtsNarrator(voiceName: 'Aaron', locale: 'en-US'),
  ],
  'ur': [
    TtsNarrator(voiceName: 'ur-pk-x-urf-local', locale: 'ur-PK'),
    TtsNarrator(voiceName: 'ur-pk-x-urm-local', locale: 'ur-PK'),
  ],
  'ar': [
    TtsNarrator(voiceName: 'ar-xa-x-arc-local', locale: 'ar-SA'),
    TtsNarrator(voiceName: 'Maged', locale: 'ar-SA'),
    TtsNarrator(voiceName: 'ar-xa-x-ard-local', locale: 'ar-SA'),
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
