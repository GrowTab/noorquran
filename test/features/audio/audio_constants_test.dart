import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/core/constants/audio_constants.dart';

void main() {
  test('builds the expected per-Ayah CDN URL', () {
    final url = AudioConstants.ayahAudioUrl(1, 'ar.alafasy');

    expect(url, 'https://cdn.islamic.network/quran/audio/128/ar.alafasy/1.mp3');
  });

  test('honors a custom bitrate', () {
    final url = AudioConstants.ayahAudioUrl(6236, 'ar.husary', bitrate: 64);

    expect(url, 'https://cdn.islamic.network/quran/audio/64/ar.husary/6236.mp3');
  });
}
