import 'package:equatable/equatable.dart';

class TranslationEdition extends Equatable {
  final String identifier;
  final String language;
  final String name;

  const TranslationEdition({required this.identifier, required this.language, required this.name});

  @override
  List<Object?> get props => [identifier, language, name];
}

const List<TranslationEdition> kAvailableTranslations = [
  TranslationEdition(identifier: 'en.sahih', language: 'English', name: 'Saheeh International'),
  TranslationEdition(identifier: 'ur.jalandhry', language: 'Urdu', name: 'Fateh Muhammad Jalandhry'),
  TranslationEdition(identifier: 'ar.muyassar', language: 'Arabic', name: 'Tafsir Al-Muyassar'),
];

/// Shared by [TranslationEditionSpeech.ttsLanguageCode] and any other
/// consumer that only has the language string (e.g. translation-audio
/// sources choosing a TTS fallback), so the mapping lives in one place.
String ttsLanguageCodeFor(String language) => switch (language) {
      'Urdu' => 'ur-PK',
      'Arabic' => 'ar-SA',
      _ => 'en-US',
    };

extension TranslationEditionSpeech on TranslationEdition {
  String get ttsLanguageCode => ttsLanguageCodeFor(language);

  String get flagEmoji => switch (language) {
        'Urdu' => '🇵🇰',
        'Arabic' => '🇸🇦',
        'French' => '🇫🇷',
        'Turkish' => '🇹🇷',
        _ => '🇬🇧',
      };
}
