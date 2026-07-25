import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/constants/audio_constants.dart';

/// Resolves a playable URI for a translation-audio verse, caching
/// downloaded files on disk for offline playback.
///
/// A cache hit returns the local file path with no network call. A cache
/// miss returns the remote CDN URL immediately (so playback never waits on
/// a download) and kicks off a background download to populate the cache
/// for next time. Downloads are atomic: written to a `.part` file and
/// renamed on success, so an interrupted download never leaves a corrupt
/// file behind — the next request simply retries from scratch.
class TranslationAudioCacheDataSource {
  final Dio _dio;
  final Set<String> _downloading = {};

  TranslationAudioCacheDataSource(this._dio);

  Future<Directory> _cacheDirFor(String edition) async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}/translation_audio/$edition');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  Future<File> _fileFor(String edition, int globalAyahNumber) async {
    final dir = await _cacheDirFor(edition);
    return File('${dir.path}/$globalAyahNumber.mp3');
  }

  Future<String> resolvePlayableUri(String edition, int globalAyahNumber, int bitrate) async {
    final file = await _fileFor(edition, globalAyahNumber);
    if (await file.exists()) return file.path;

    unawaited(_downloadInBackground(edition, globalAyahNumber, bitrate, file));
    return AudioConstants.ayahAudioUrl(globalAyahNumber, edition, bitrate: bitrate);
  }

  Future<void> prefetchSurah(String edition, List<int> globalAyahNumbers, int bitrate) async {
    for (final ayah in globalAyahNumbers) {
      final file = await _fileFor(edition, ayah);
      if (await file.exists()) continue;
      await _downloadInBackground(edition, ayah, bitrate, file);
    }
  }

  Future<void> _downloadInBackground(String edition, int globalAyahNumber, int bitrate, File file) async {
    final key = '$edition/$globalAyahNumber';
    if (_downloading.contains(key)) return;
    if (await file.exists()) return;
    _downloading.add(key);

    final tmp = File('${file.path}.part');
    try {
      final url = AudioConstants.ayahAudioUrl(globalAyahNumber, edition, bitrate: bitrate);
      await _dio.download(url, tmp.path);
      if (await tmp.exists()) await tmp.rename(file.path);
    } catch (_) {
      if (await tmp.exists()) await tmp.delete();
    } finally {
      _downloading.remove(key);
    }
  }
}
