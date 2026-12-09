import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/daily_verse.dart';
import '../entities/last_read.dart';
import '../entities/surah_summary.dart';

abstract class HomeRepository {
  Future<Either<Failure, List<SurahSummary>>> getSurahList();

  Future<Either<Failure, DailyVerse>> getDailyVerse({required String translationEdition});

  Future<Either<Failure, LastRead?>> getLastRead();

  Future<Either<Failure, Unit>> saveLastRead(LastRead lastRead);

  Future<Either<Failure, List<SurahSummary>>> getRecentlyPlayed();

  Future<Either<Failure, Unit>> addRecentlyPlayed(SurahSummary surah);
}
