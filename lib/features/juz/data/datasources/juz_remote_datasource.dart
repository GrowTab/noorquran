import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/juz_detail_model.dart';

/// Fetches a Juz's Arabic text and translation from
/// `GET /juz/{n}/{edition}` on https://alquran.cloud/api.
abstract class JuzRemoteDataSource {
  Future<JuzDetailModel> getJuzDetail({required int juzNumber, required String translationEdition});
}

class JuzRemoteDataSourceImpl implements JuzRemoteDataSource {
  final Dio dio;

  const JuzRemoteDataSourceImpl(this.dio);

  @override
  Future<JuzDetailModel> getJuzDetail({required int juzNumber, required String translationEdition}) async {
    try {
      final arabicResponse = await dio.get(ApiConstants.juzByNumber(juzNumber));
      final translationResponse = await dio.get(
        ApiConstants.juzByNumber(juzNumber, edition: translationEdition),
      );

      final arabicJuzJson = arabicResponse.data['data'] as Map<String, dynamic>;
      final translationAyahs = translationResponse.data['data']['ayahs'] as List<dynamic>;
      final translationTexts = translationAyahs.map((a) => a['text'] as String).toList();

      return JuzDetailModel.fromJson(
        juzNumber: juzNumber,
        arabicJuzJson: arabicJuzJson,
        translationTexts: translationTexts,
      );
    } on DioException {
      throw const ServerException('Failed to fetch the Juz.');
    } on TypeError {
      throw const ParsingException();
    }
  }
}
