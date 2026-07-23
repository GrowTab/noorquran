import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';

/// Pre-fetches every Surah's Arabic text and translation so Dio's cache
/// interceptor persists them to disk — the same requests the Reader screen
/// would make on demand, just run upfront for all 114 Surahs.
abstract class DownloadsRemoteDataSource {
  Future<void> fetchAllSurahs({
    required String translationEdition,
    required void Function(int completed, int total) onProgress,
  });
}

class DownloadsRemoteDataSourceImpl implements DownloadsRemoteDataSource {
  static const int _totalSurahs = 114;

  final Dio dio;

  const DownloadsRemoteDataSourceImpl(this.dio);

  @override
  Future<void> fetchAllSurahs({
    required String translationEdition,
    required void Function(int completed, int total) onProgress,
  }) async {
    try {
      for (var surahNumber = 1; surahNumber <= _totalSurahs; surahNumber++) {
        await dio.get(ApiConstants.surahByNumber(surahNumber));
        await dio.get(ApiConstants.surahByNumber(surahNumber, edition: translationEdition));
        onProgress(surahNumber, _totalSurahs);
      }
    } on DioException {
      throw const ServerException('Download failed. Check your connection and try again.');
    }
  }
}
