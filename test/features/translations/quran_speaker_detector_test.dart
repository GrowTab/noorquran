import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/translations/domain/entities/speaker_gender.dart';
import 'package:noor_quran/features/translations/domain/services/quran_speaker_detector.dart';

void main() {
  const detector = QuranSpeakerDetector();

  test('detects a male speaker for a Musa (AS) dialogue verse', () {
    final speaker = detector.detect(surahNumber: 20, ayahNumberInSurah: 25);
    expect(speaker.gender, SpeakerGender.male);
  });

  test('detects a female speaker for a Maryam (AS) dialogue verse', () {
    final speaker = detector.detect(surahNumber: 19, ayahNumberInSurah: 18);
    expect(speaker.gender, SpeakerGender.female);
  });

  test('falls back to the neutral narrator for plain narration', () {
    final speaker = detector.detect(surahNumber: 1, ayahNumberInSurah: 1);
    expect(speaker.gender, SpeakerGender.neutral);
  });

  test('falls back to the neutral narrator for an out-of-range ayah', () {
    final speaker = detector.detect(surahNumber: 999, ayahNumberInSurah: 999);
    expect(speaker.gender, SpeakerGender.neutral);
  });
}
