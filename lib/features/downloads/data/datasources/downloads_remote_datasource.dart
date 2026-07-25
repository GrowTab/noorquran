import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/surah_meta.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/network/retry_policy.dart';
import '../../domain/entities/download_status.dart';

abstract class DownloadsRemoteDataSource {
  Future<void> fetchAllSurahs({
    required String translationEdition,
    required int resumeFromSurah,
    required int initialDownloadedBytes,
    required NetworkInfo networkInfo,
    required DownloadProgressCallback onProgress,
    required void Function(bool waiting) onWaitingForNetwork,
  });
}

class DownloadsRemoteDataSourceImpl implements DownloadsRemoteDataSource {
  static const int _totalSurahs = 114;

  // Calibrated from typical alquran.cloud surah JSON payload sizes (Arabic + translation).
  static const int _averageBytesPerAyah = 340;

  final Dio dio;

  const DownloadsRemoteDataSourceImpl(this.dio);

  bool _isConnectivityError(Object error) =>
      error is DioException &&
      (error.type == DioExceptionType.connectionError ||
          error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout ||
          error.type == DioExceptionType.sendTimeout);

  int _payloadBytes(Response response) {
    final data = response.data;
    if (data == null) return 0;
    return utf8.encode(jsonEncode(data)).length;
  }

  @override
  Future<void> fetchAllSurahs({
    required String translationEdition,
    required int resumeFromSurah,
    required int initialDownloadedBytes,
    required NetworkInfo networkInfo,
    required DownloadProgressCallback onProgress,
    required void Function(bool waiting) onWaitingForNetwork,
  }) async {
    final estimatedTotalBytes = kSurahMetaTable.fold<int>(
      0,
      (sum, meta) => sum + (meta.ayahCount * _averageBytesPerAyah * 2),
    );

    var downloadedBytes = initialDownloadedBytes;

    try {
      for (var surahNumber = resumeFromSurah; surahNumber <= _totalSurahs; surahNumber++) {
        final meta = kSurahMetaTable[surahNumber - 1];

        final bytes = await _fetchSurahWithRetry(
          surahNumber: surahNumber,
          translationEdition: translationEdition,
          networkInfo: networkInfo,
          onWaitingForNetwork: onWaitingForNetwork,
        );

        downloadedBytes += bytes;
        onProgress(
          completed: surahNumber,
          total: _totalSurahs,
          downloadedBytes: downloadedBytes,
          totalBytes: estimatedTotalBytes,
          currentSurahName: meta.nameEnglish,
        );
      }
    } on DioException {
      throw const ServerException('Download failed. Check your connection and try again.');
    }
  }

  Future<int> _fetchSurahWithRetry({
    required int surahNumber,
    required String translationEdition,
    required NetworkInfo networkInfo,
    required void Function(bool waiting) onWaitingForNetwork,
  }) async {
    while (true) {
      try {
        return await retryWithBackoff<int>(
          () async {
            final arabicResponse = await dio.get(ApiConstants.surahByNumber(surahNumber));
            final translationResponse = await dio.get(
              ApiConstants.surahByNumber(surahNumber, edition: translationEdition),
            );

            final arabicOk = arabicResponse.statusCode == 200 && arabicResponse.data != null;
            final translationOk = translationResponse.statusCode == 200 && translationResponse.data != null;
            if (!arabicOk || !translationOk) {
              throw const ServerException('Received an incomplete response while downloading.');
            }

            return _payloadBytes(arabicResponse) + _payloadBytes(translationResponse);
          },
        );
      } catch (error) {
        if (!_isConnectivityError(error)) rethrow;

        onWaitingForNetwork(true);
        final alreadyConnected = await networkInfo.isConnected;
        if (!alreadyConnected) {
          await networkInfo.onConnectivityChanged.firstWhere((connected) => connected);
        }
        onWaitingForNetwork(false);
        // Loop back and retry this same surah now that connectivity is restored.
      }
    }
  }
}
