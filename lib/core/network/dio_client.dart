import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';

import '../constants/api_constants.dart';

/// Builds the singleton [Dio] instance used by all remote data sources.
/// Responses are cached via [CacheStore] so previously fetched Surahs/Ayahs
/// remain available for a period even without an explicit offline sync,
/// satisfying the "graceful offline" requirement on top of the dedicated
/// Drift-backed offline database.
class DioClient {
  const DioClient._();

  static Dio create(CacheStore cacheStore, {String baseUrl = ApiConstants.baseUrl}) {
    final dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: ApiConstants.connectTimeout,
        receiveTimeout: ApiConstants.receiveTimeout,
        responseType: ResponseType.json,
      ),
    );

    final cacheOptions = CacheOptions(
      store: cacheStore,
      policy: CachePolicy.forceCache,
      hitCacheOnErrorExcept: [401, 403],
      maxStale: const Duration(days: 30),
      priority: CachePriority.normal,
    );

    dio.interceptors.add(DioCacheInterceptor(options: cacheOptions));

    dio.interceptors.add(
      LogInterceptor(
        requestBody: false,
        responseBody: false,
        logPrint: (_) {}, // wired to a real logger in production builds
      ),
    );

    return dio;
  }
}
