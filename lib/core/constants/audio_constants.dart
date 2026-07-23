/// Per-Ayah recitation audio, served by the same CDN that powers
/// alquran.cloud (islamic.network). Each Ayah has its own mp3 keyed by its
/// global Ayah number (1-6236) and reciter "edition" identifier, which lets
/// playback follow the currently-highlighted Ayah exactly — a single
/// per-Surah file would not allow that.
class AudioConstants {
  const AudioConstants._();

  static const String _cdnBase = 'https://cdn.islamic.network/quran/audio';
  static const int defaultBitrate = 128;

  static String ayahAudioUrl(int globalAyahNumber, String reciterEdition, {int bitrate = defaultBitrate}) =>
      '$_cdnBase/$bitrate/$reciterEdition/$globalAyahNumber.mp3';
}
