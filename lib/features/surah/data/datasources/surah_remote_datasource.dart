import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/surah_model.dart';

/// Talks to `GET /surah` on https://alquran.cloud/api for the full 114-surah
/// list. Responses are cached transparently by Dio's cache interceptor.
abstract class SurahRemoteDataSource {
  Future<List<SurahModel>> getAllSurahs();
}

class SurahRemoteDataSourceImpl implements SurahRemoteDataSource {
  final Dio dio;

  const SurahRemoteDataSourceImpl(this.dio);

  @override
  Future<List<SurahModel>> getAllSurahs() async {
    try {
      final response = await dio.get(ApiConstants.surahList());
      final data = response.data['data'] as List<dynamic>;
      return data.map((json) => SurahModel.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException {
      throw const ServerException('Failed to fetch the Surah list.');
    } on TypeError {
      throw const ParsingException();
    }
  }
}
