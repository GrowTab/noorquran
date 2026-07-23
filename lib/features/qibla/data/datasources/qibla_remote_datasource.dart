import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/qibla_direction.dart';

abstract class QiblaRemoteDataSource {
  Future<QiblaDirection> getQiblaDirection({required double latitude, required double longitude});
}

class QiblaRemoteDataSourceImpl implements QiblaRemoteDataSource {
  static const String _baseUrl = 'https://api.aladhan.com/v1';

  // Kaaba coordinates.
  static const double _kaabaLat = 21.4225;
  static const double _kaabaLng = 39.8262;

  final Dio dio;

  const QiblaRemoteDataSourceImpl(this.dio);

  @override
  Future<QiblaDirection> getQiblaDirection({required double latitude, required double longitude}) async {
    try {
      final response = await dio.get('$_baseUrl/qibla/$latitude/$longitude');
      final data = response.data['data'] as Map<String, dynamic>;
      final bearing = (data['direction'] as num).toDouble();
      return QiblaDirection(
        bearingDegrees: bearing,
        distanceKm: _haversineKm(latitude, longitude, _kaabaLat, _kaabaLng),
      );
    } on DioException {
      throw const ServerException('Failed to fetch the Qibla direction.');
    } on TypeError {
      throw const ParsingException();
    }
  }

  static double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(lat2 - lat1);
    final dLng = _toRadians(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat1)) * math.cos(_toRadians(lat2)) * math.sin(dLng / 2) * math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180;
}
