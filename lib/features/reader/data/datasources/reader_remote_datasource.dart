import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/surah_detail_model.dart';

/// Fetches a Surah's Arabic text and translation from
/// `GET /surah/{n}/{edition}` on https://alquran.cloud/api, called once per
/// edition and merged into a single [SurahDetailModel].
abstract class ReaderRemoteDataSource {
  Future<SurahDetailModel> getSurahDetail({required int surahNumber, required String translationEdition});
}

class ReaderRemoteDataSourceImpl implements ReaderRemoteDataSource {
  final Dio dio;

  const ReaderRemoteDataSourceImpl(this.dio);

  @override
  Future<SurahDetailModel> getSurahDetail({
    required int surahNumber,
    required String translationEdition,
  }) async {
    try {
      final arabicResponse = await dio.get(ApiConstants.surahByNumber(surahNumber));
      final translationResponse = await dio.get(
        ApiConstants.surahByNumber(surahNumber, edition: translationEdition),
      );

      final arabicSurahJson = arabicResponse.data['data'] as Map<String, dynamic>;
      final translationAyahs = translationResponse.data['data']['ayahs'] as List<dynamic>;
      final translationTexts = translationAyahs.map((a) => a['text'] as String).toList();

      return SurahDetailModel.fromJson(arabicSurahJson: arabicSurahJson, translationTexts: translationTexts);
    } on DioException {
      throw const ServerException('Failed to fetch the Surah.');
    } on TypeError {
      throw const ParsingException();
    }
  }
}
