import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../models/search_result_model.dart';

/// Calls `GET /search/{keyword}/all/{edition}` on https://alquran.cloud/api.
/// AlQuran Cloud returns HTTP 400 (surfaced by Dio as a [DioException]) when
/// there are zero matches, which this maps to an empty list rather than an
/// error — "no results" is a valid, expected outcome for search.
abstract class SearchRemoteDataSource {
  Future<List<SearchResultModel>> search({required String keyword, required String edition});
}

class SearchRemoteDataSourceImpl implements SearchRemoteDataSource {
  final Dio dio;

  const SearchRemoteDataSourceImpl(this.dio);

  @override
  Future<List<SearchResultModel>> search({required String keyword, required String edition}) async {
    try {
      final response = await dio.get(ApiConstants.search(keyword, edition: edition));
      final matches = response.data['data']['matches'] as List<dynamic>;
      return matches.map((json) => SearchResultModel.fromJson(json as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) return [];
      throw const ServerException('Failed to search the Quran.');
    } on TypeError {
      throw const ParsingException();
    }
  }
}
