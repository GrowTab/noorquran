import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/daily_verse_model.dart';
import '../models/surah_summary_model.dart';

abstract class HomeRemoteDataSource {
  Future<List<SurahSummaryModel>> getSurahList();
  Future<DailyVerseModel> getAyah(int globalAyahNumber, {required String translationEdition});
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final Dio dio;

  const HomeRemoteDataSourceImpl(this.dio);

  @override
  Future<List<SurahSummaryModel>> getSurahList() async {
    try {
      final response = await dio.get(ApiConstants.surahList());
      final data = response.data['data'] as List<dynamic>;
      return data.map((json) => SurahSummaryModel.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException {
      throw const ServerException('Failed to fetch Surah list.');
    } on TypeError {
      throw const ParsingException();
    }
  }

  @override
  Future<DailyVerseModel> getAyah(int globalAyahNumber, {required String translationEdition}) async {
    try {
      final arabicResponse = await dio.get(ApiConstants.ayahByNumber(globalAyahNumber));
      final translationResponse = await dio.get(
        ApiConstants.ayahByNumber(globalAyahNumber, edition: translationEdition),
      );

      final arabicJson = arabicResponse.data['data'] as Map<String, dynamic>;
      final translationText = translationResponse.data['data']['text'] as String;

      return DailyVerseModel.fromAyahJson(arabicAyahJson: arabicJson, translationText: translationText);
    } on DioException {
      throw const ServerException('Failed to fetch the daily verse.');
    } on TypeError {
      throw const ParsingException();
    }
  }
}
