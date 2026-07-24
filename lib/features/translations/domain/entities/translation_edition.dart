import 'package:equatable/equatable.dart';

/// A translation "edition" as AlQuran Cloud identifies it (e.g.
/// `en.sahih`), tagged with the human-facing language/name shown in
/// pickers.
class TranslationEdition extends Equatable {
  final String identifier;
  final String language;
  final String name;

  const TranslationEdition({required this.identifier, required this.language, required this.name});

  @override
  List<Object?> get props => [identifier, language, name];
}

/// The three languages the spec requires (English, Urdu, Arabic), each
/// backed by a well-known AlQuran Cloud edition. This is a static, offline
/// list rather than a call to `/edition/language/{lang}` — the API lists
/// dozens of editions per language and a curated default keeps the picker
/// simple; the full catalogue can be added later as an "advanced" option.
const List<TranslationEdition> kAvailableTranslations = [
  TranslationEdition(identifier: 'en.sahih', language: 'English', name: 'Saheeh International'),
  TranslationEdition(identifier: 'ur.jalandhry', language: 'Urdu', name: 'Fateh Muhammad Jalandhry'),
  TranslationEdition(identifier: 'ar.muyassar', language: 'Arabic', name: 'Tafsir Al-Muyassar'),
];

/// Maps a translation edition's language to a `flutter_tts` language code,
/// for spoken-translation playback in the Listening Experience.
extension TranslationEditionSpeech on TranslationEdition {
  String get ttsLanguageCode => switch (language) {
        'Urdu' => 'ur-PK',
        'Arabic' => 'ar-SA',
        _ => 'en-US',
      };
}
