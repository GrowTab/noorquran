import 'package:dartz/dartz.dart';

import '../../../../core/constants/surah_meta.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/search_result.dart';
import '../../domain/entities/surah_quick_match.dart';
import '../../domain/repositories/search_repository.dart';
import '../datasources/search_remote_datasource.dart';

class SearchRepositoryImpl implements SearchRepository {
  final SearchRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  const SearchRepositoryImpl({required this.remoteDataSource, required this.networkInfo});

  @override
  Future<Either<Failure, List<SearchResult>>> search({required String keyword, required String edition}) async {
    if (!await networkInfo.isConnected) {
      return const Left(NetworkFailure('Search requires an internet connection.'));
    }
    try {
      final results = await remoteDataSource.search(keyword: keyword, edition: edition);
      return Right(results);
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } on ParsingException catch (e) {
      return Left(ParsingFailure(e.message));
    }
  }

  @override
  List<SurahQuickMatch> searchSurahsLocally(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return [];

    final asNumber = int.tryParse(trimmed);
    if (asNumber != null) {
      final match = kSurahMetaTable.where((s) => s.number == asNumber);
      return match.isEmpty ? [] : [SurahQuickMatch(number: match.first.number, nameEnglish: match.first.nameEnglish)];
    }

    return kSurahMetaTable
        .where((s) => s.nameEnglish.toLowerCase().contains(trimmed))
        .map((s) => SurahQuickMatch(number: s.number, nameEnglish: s.nameEnglish))
        .toList();
  }
}
