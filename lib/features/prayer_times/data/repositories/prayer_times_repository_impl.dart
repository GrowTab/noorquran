import 'package:dartz/dartz.dart';

import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/prayer_location.dart';
import '../../domain/entities/prayer_settings.dart';
import '../../domain/entities/prayer_timings.dart';
import '../../domain/repositories/prayer_times_repository.dart';
import '../datasources/prayer_times_local_datasource.dart';
import '../datasources/prayer_times_remote_datasource.dart';
import '../models/prayer_location_model.dart';
import '../models/prayer_settings_model.dart';

class PrayerTimesRepositoryImpl implements PrayerTimesRepository {
  final PrayerTimesRemoteDataSource remoteDataSource;
  final PrayerTimesLocalDataSource localDataSource;
  final NetworkInfo networkInfo;

  const PrayerTimesRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
    required this.networkInfo,
  });

  String _dateKey(DateTime date) => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  String _monthKey(int year, int month) => '$year-${month.toString().padLeft(2, '0')}';

  @override
  Future<Either<Failure, PrayerTimings>> getTodayTimings({
    required PrayerLocation location,
    required PrayerSettings settings,
    DateTime? date,
  }) async {
    final targetDate = date ?? DateTime.now();
    final dateKey = _dateKey(targetDate);

    try {
      if (!await networkInfo.isConnected) {
        final cached = localDataSource.getCachedTimings(dateKey);
        if (cached != null) return Right(cached);
        return const Left(NetworkFailure('No internet connection and today\'s timings are not cached yet.'));
      }

      final timings = await remoteDataSource.getTimings(location: location, settings: settings, date: targetDate);
      await localDataSource.cacheTimings(dateKey, timings);
      return Right(timings);
    } on ServerException catch (e) {
      final cached = localDataSource.getCachedTimings(dateKey);
      if (cached != null) return Right(cached);
      return Left(ServerFailure(e.message));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    } catch (_) {
      return const Left(UnexpectedFailure('Failed to load prayer timings.'));
    }
  }

  @override
  Future<Either<Failure, List<PrayerTimings>>> getMonthlyTimings({
    required PrayerLocation location,
    required PrayerSettings settings,
    required int year,
    required int month,
  }) async {
    final monthKey = _monthKey(year, month);

    try {
      if (!await networkInfo.isConnected) {
        final cached = localDataSource.getCachedMonth(monthKey);
        if (cached != null) return Right(cached);
        return const Left(NetworkFailure('No internet connection and this month is not cached yet.'));
      }

      final timings = await remoteDataSource.getCalendar(location: location, settings: settings, year: year, month: month);
      await localDataSource.cacheMonth(monthKey, timings);
      return Right(timings);
    } on ServerException catch (e) {
      final cached = localDataSource.getCachedMonth(monthKey);
      if (cached != null) return Right(cached);
      return Left(ServerFailure(e.message));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    } catch (_) {
      return const Left(UnexpectedFailure('Failed to load the monthly prayer calendar.'));
    }
  }

  @override
  PrayerSettings getPrayerSettings() => localDataSource.getSettings();

  @override
  Future<void> savePrayerSettings(PrayerSettings settings) =>
      localDataSource.saveSettings(PrayerSettingsModel.fromEntity(settings));

  @override
  PrayerLocation? getPrayerLocation() => localDataSource.getLocation();

  @override
  Future<void> savePrayerLocation(PrayerLocation location) =>
      localDataSource.saveLocation(PrayerLocationModel.fromEntity(location));
}
