
class AudioConstants {
  const AudioConstants._();

  static const String _cdnBase = 'https://cdn.islamic.network/quran/audio';
  static const int defaultBitrate = 128;

  static String ayahAudioUrl(int globalAyahNumber, String reciterEdition, {int bitrate = defaultBitrate}) =>
      '$_cdnBase/$bitrate/$reciterEdition/$globalAyahNumber.mp3';
}
