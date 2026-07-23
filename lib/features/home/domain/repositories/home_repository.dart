import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/daily_verse.dart';
import '../entities/last_read.dart';
import '../entities/surah_summary.dart';

/// Contract implemented by the Home data layer. The domain layer (use cases)
/// depends only on this abstraction, never on Dio/Hive directly, so the
/// implementation can be swapped or mocked freely in tests.
abstract class HomeRepository {
  /// Full 114-surah list (used to derive "Popular Surahs"), sourced from the
  /// same cached list the Surah feature uses.
  Future<Either<Failure, List<SurahSummary>>> getSurahList();

  /// A pseudo-random Ayah + translation for the "Daily Verse" card. Seeded
  /// by the day-of-year so it stays stable for the whole day.
  Future<Either<Failure, DailyVerse>> getDailyVerse();

  /// The user's saved reading position, or null if they haven't read yet.
  Future<Either<Failure, LastRead?>> getLastRead();

  Future<Either<Failure, Unit>> saveLastRead(LastRead lastRead);

  /// Recently played Surah/reciter combos, most recent first.
  Future<Either<Failure, List<SurahSummary>>> getRecentlyPlayed();
}
