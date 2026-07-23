import 'package:dio/dio.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/entities/prayer_location.dart';
import '../../domain/entities/prayer_name.dart';
import '../../domain/entities/prayer_settings.dart';
import '../models/prayer_timings_model.dart';

/// Talks to the AlAdhan API (https://aladhan.com/api). Uses absolute URLs
/// since the app's shared [Dio] instance is base-urled to AlQuran Cloud for
/// the rest of the app.
abstract class PrayerTimesRemoteDataSource {
  Future<PrayerTimingsModel> getTimings({
    required PrayerLocation location,
    required PrayerSettings settings,
    required DateTime date,
  });

  Future<List<PrayerTimingsModel>> getCalendar({
    required PrayerLocation location,
    required PrayerSettings settings,
    required int year,
    required int month,
  });
}

class PrayerTimesRemoteDataSourceImpl implements PrayerTimesRemoteDataSource {
  static const String _baseUrl = 'https://api.aladhan.com/v1';

  final Dio dio;

  const PrayerTimesRemoteDataSourceImpl(this.dio);

  Map<String, dynamic> _commonParams(PrayerLocation location, PrayerSettings settings) {
    final params = <String, dynamic>{
      'latitude': location.latitude,
      'longitude': location.longitude,
      'method': settings.calculationMethod.apiValue,
      'school': settings.madhab.apiValue,
    };
    if (settings.tuneOffsetsMinutes.isNotEmpty) {
      // AlAdhan `tune` order: Imsak,Fajr,Sunrise,Dhuhr,Asr,Sunset,Maghrib,Isha,Midnight
      final t = settings.tuneOffsetsMinutes;
      params['tune'] =
          '0,${t[PrayerName.fajr] ?? 0},0,${t[PrayerName.dhuhr] ?? 0},${t[PrayerName.asr] ?? 0},0,'
          '${t[PrayerName.maghrib] ?? 0},${t[PrayerName.isha] ?? 0},0';
    }
    return params;
  }

  @override
  Future<PrayerTimingsModel> getTimings({
    required PrayerLocation location,
    required PrayerSettings settings,
    required DateTime date,
  }) async {
    try {
      final timestamp = (date.millisecondsSinceEpoch / 1000).round();
      final response = await dio.get(
        '$_baseUrl/timings/$timestamp',
        queryParameters: _commonParams(location, settings),
      );
      final data = response.data['data'] as Map<String, dynamic>;
      return PrayerTimingsModel.fromAlAdhanJson(data);
    } on DioException {
      throw const ServerException('Failed to fetch prayer timings.');
    } on TypeError {
      throw const ParsingException();
    } on FormatException {
      throw const ParsingException();
    }
  }

  @override
  Future<List<PrayerTimingsModel>> getCalendar({
    required PrayerLocation location,
    required PrayerSettings settings,
    required int year,
    required int month,
  }) async {
    try {
      final response = await dio.get(
        '$_baseUrl/calendar/$year/$month',
        queryParameters: _commonParams(location, settings),
      );
      final data = response.data['data'] as List<dynamic>;
      return data.map((e) => PrayerTimingsModel.fromAlAdhanJson(e as Map<String, dynamic>)).toList();
    } on DioException {
      throw const ServerException('Failed to fetch the monthly prayer calendar.');
    } on TypeError {
      throw const ParsingException();
    } on FormatException {
      throw const ParsingException();
    }
  }
}
