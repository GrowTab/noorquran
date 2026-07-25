import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// A professionally recorded, verse-by-verse translation audio narrator,
/// sourced from the same CDN used for Arabic recitation
/// (cdn.islamic.network/quran/audio). Mirrors [Reciter] but keyed by
/// translation language rather than reciter style, and carries the bitrate
/// actually available for that edition on the CDN.
class TranslationAudioNarrator extends Equatable {
  final String edition;
  final String language;
  final String name;
  final int bitrate;

  const TranslationAudioNarrator({
    required this.edition,
    required this.language,
    required this.name,
    required this.bitrate,
  });

  @override
  List<Object?> get props => [edition, language, name, bitrate];
}

const List<TranslationAudioNarrator> kAvailableTranslationAudioNarrators = [
  TranslationAudioNarrator(
    edition: 'en.walk',
    language: 'English',
    name: 'Ibrahim Walk (Sahih International)',
    bitrate: 192,
  ),
  TranslationAudioNarrator(
    edition: 'ur.khan',
    language: 'Urdu',
    name: 'Shamshad Ali Khan',
    bitrate: 64,
  ),
];

/// Resolves the narrator for a translation language, if human-recorded
/// audio is available for it. Adding a new language/provider is a matter of
/// appending an entry above — nothing else needs to change.
TranslationAudioNarrator? narratorForLanguage(String language) =>
    kAvailableTranslationAudioNarrators.firstWhereOrNull((n) => n.language == language);
