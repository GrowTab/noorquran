import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/listening_experience/domain/entities/translation_audio_narrator.dart';

void main() {
  test('resolves the English narrator', () {
    final narrator = narratorForLanguage('English');
    expect(narrator?.edition, 'en.walk');
    expect(narrator?.bitrate, 192);
  });

  test('resolves the Urdu narrator', () {
    final narrator = narratorForLanguage('Urdu');
    expect(narrator?.edition, 'ur.khan');
    expect(narrator?.bitrate, 64);
  });

  test('returns null for a language with no recorded narrator', () {
    expect(narratorForLanguage('Arabic'), isNull);
    expect(narratorForLanguage('French'), isNull);
  });
}
