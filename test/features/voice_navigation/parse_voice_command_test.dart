import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/voice_navigation/domain/entities/voice_command.dart';
import 'package:noor_quran/features/voice_navigation/domain/entities/voice_locale.dart';
import 'package:noor_quran/features/voice_navigation/domain/usecases/parse_voice_command.dart';

void main() {
  const parser = ParseVoiceCommand();

  group('Surah open phrasing variations all resolve the same way', () {
    const phrases = [
      'open surah yasin',
      'open yasin',
      'take me to yasin',
      'go to yasin',
      'show me surah yasin',
      'navigate to surah yasin',
    ];

    for (final phrase in phrases) {
      test('"$phrase" -> openSurah with name query "yasin"', () {
        final command = parser.call(rawText: phrase, locale: VoiceLocale.en);
        expect(command.type, VoiceCommandType.openSurah);
        expect(command.surahNameQuery, 'yasin');
        expect(command.isConfident, isTrue);
      });
    }

    test('open surah by number', () {
      final command = parser.call(rawText: 'open surah 36', locale: VoiceLocale.en);
      expect(command.type, VoiceCommandType.openSurah);
      expect(command.surahNumber, 36);
      expect(command.surahNameQuery, isNull);
    });
  });

  group('Juz / Page / Ayah navigation', () {
    test('"Open Juz 15"', () {
      final command = parser.call(rawText: 'open juz 15', locale: VoiceLocale.en);
      expect(command.type, VoiceCommandType.openJuz);
      expect(command.juzNumber, 15);
    });

    test('"Go to Page 250"', () {
      final command = parser.call(rawText: 'go to page 250', locale: VoiceLocale.en);
      expect(command.type, VoiceCommandType.openPage);
      expect(command.pageNumber, 250);
    });

    test('"Go to Ayah 25" without Surah context', () {
      final command = parser.call(rawText: 'go to ayah 25', locale: VoiceLocale.en);
      expect(command.type, VoiceCommandType.openAyah);
      expect(command.ayahNumber, 25);
    });
  });

  group('Playback commands', () {
    test('"Play Surah Rahman"', () {
      final command = parser.call(rawText: 'play surah rahman', locale: VoiceLocale.en);
      expect(command.type, VoiceCommandType.play);
      expect(command.surahNameQuery, 'rahman');
    });

    test('"Play Ayah 25"', () {
      final command = parser.call(rawText: 'play ayah 25', locale: VoiceLocale.en);
      expect(command.type, VoiceCommandType.play);
      expect(command.ayahNumber, 25);
    });

    test('"Pause"', () {
      expect(parser.call(rawText: 'pause', locale: VoiceLocale.en).type, VoiceCommandType.pause);
    });

    test('"Resume"', () {
      expect(parser.call(rawText: 'resume', locale: VoiceLocale.en).type, VoiceCommandType.resume);
    });

    test('"Next Ayah"', () {
      expect(parser.call(rawText: 'next ayah', locale: VoiceLocale.en).type, VoiceCommandType.nextAyah);
    });

    test('"Previous Ayah"', () {
      expect(parser.call(rawText: 'previous ayah', locale: VoiceLocale.en).type, VoiceCommandType.previousAyah);
    });

    test('"Repeat this Ayah"', () {
      expect(parser.call(rawText: 'repeat this ayah', locale: VoiceLocale.en).type, VoiceCommandType.repeatAyah);
    });

    test('"Repeat this Surah"', () {
      expect(parser.call(rawText: 'repeat this surah', locale: VoiceLocale.en).type, VoiceCommandType.repeatSurah);
    });
  });

  group('Bookmarks', () {
    test('"Bookmark this verse"', () {
      expect(parser.call(rawText: 'bookmark this verse', locale: VoiceLocale.en).type, VoiceCommandType.bookmarkVerse);
    });

    test('"Add this verse to Favorites"', () {
      expect(
        parser.call(rawText: 'add this verse to favorites', locale: VoiceLocale.en).type,
        VoiceCommandType.bookmarkVerse,
      );
    });
  });

  group('Search', () {
    test('"Search for patience" defaults to translation search', () {
      final command = parser.call(rawText: 'search for patience', locale: VoiceLocale.en);
      expect(command.type, VoiceCommandType.searchTranslation);
      expect(command.searchQuery, 'patience');
    });

    test('"Find verses about parents" is topic search', () {
      final command = parser.call(rawText: 'find verses about parents', locale: VoiceLocale.en);
      expect(command.type, VoiceCommandType.searchTopic);
    });
  });

  group('Settings / reading', () {
    test('"Increase font size"', () {
      expect(parser.call(rawText: 'increase font', locale: VoiceLocale.en).type, VoiceCommandType.increaseFont);
    });

    test('"Turn on Dark Mode"', () {
      expect(parser.call(rawText: 'turn on dark mode', locale: VoiceLocale.en).type, VoiceCommandType.nightMode);
    });

    test('"Open Settings" is a fixed-screen nav, not a settings toggle', () {
      expect(
        parser.call(rawText: 'open settings', locale: VoiceLocale.en).type,
        VoiceCommandType.openSettingsScreen,
      );
    });
  });

  group('Back / Home', () {
    test('"Go back"', () {
      expect(parser.call(rawText: 'go back', locale: VoiceLocale.en).type, VoiceCommandType.goBack);
    });

    test('"Return Home"', () {
      expect(parser.call(rawText: 'return home', locale: VoiceLocale.en).type, VoiceCommandType.returnHome);
    });
  });

  group('Unsupported / unrecognized input', () {
    test('gibberish maps to unknown with zero confidence', () {
      final command = parser.call(rawText: 'purple elephant banana', locale: VoiceLocale.en);
      expect(command.type, VoiceCommandType.unknown);
      expect(command.isConfident, isFalse);
    });
  });

  group('Arabic phrase table', () {
    test('"افتح سورة يس" resolves to openSurah', () {
      final command = parser.call(rawText: 'افتح سورة يس', locale: VoiceLocale.ar);
      expect(command.type, VoiceCommandType.openSurah);
    });

    test('"شغل" resolves to play', () {
      expect(parser.call(rawText: 'شغل سورة الرحمن', locale: VoiceLocale.ar).type, VoiceCommandType.play);
    });
  });

  group('Urdu phrase table', () {
    test('"سورہ یٰسین کھولیں" resolves to openSurah', () {
      final command = parser.call(rawText: 'سورہ یٰسین کھولیں', locale: VoiceLocale.ur);
      expect(command.type, VoiceCommandType.openSurah);
    });
  });
}
