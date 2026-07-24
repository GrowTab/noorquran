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

    final normalizedQuery = _normalizeSurahName(trimmed);
    if (normalizedQuery.isEmpty) return [];

    // Score every Surah instead of doing a single strict pass, so spelling
    // variants ("Yasin" vs. stored "Yaseen", "An-Nas" vs. stored "An-Naas")
    // still resolve without hardcoding per-Surah aliases: exact normalized
    // match first, then substring containment either direction, then a small
    // edit-distance tolerance for transliteration differences.
    final scored = <(SurahMeta surah, int score)>[];
    for (final surah in kSurahMetaTable) {
      final normalizedName = _normalizeSurahName(surah.nameEnglish.toLowerCase());
      if (normalizedName == normalizedQuery) {
        scored.add((surah, 0));
      } else if (normalizedName.contains(normalizedQuery) || normalizedQuery.contains(normalizedName)) {
        scored.add((surah, 1));
      } else {
        final distance = _levenshtein(normalizedName, normalizedQuery);
        final tolerance = (normalizedQuery.length / 3).ceil().clamp(1, 3);
        if (distance <= tolerance) scored.add((surah, 2 + distance));
      }
    }

    scored.sort((a, b) => a.$2.compareTo(b.$2));
    return scored.map((entry) => SurahQuickMatch(number: entry.$1.number, nameEnglish: entry.$1.nameEnglish)).toList();
  }

  /// Normalizes an English Surah-name transliteration so unrelated spelling
  /// choices ("Yaseen" vs "Yasin", "An-Naas" vs "An-Nas") compare equal:
  /// strips punctuation/spaces, collapses doubled letters (a common source
  /// of transliteration variance, e.g. "aa"/"ee"/"oo"), then drops a leading
  /// assimilated Arabic definite-article prefix ("al/an/ar/as/ash/at/adh")
  /// since spoken queries often omit it entirely.
  String _normalizeSurahName(String input) {
    var s = input.toLowerCase().replaceAll(RegExp(r"[^a-z]"), '');
    s = s.replaceAllMapped(RegExp(r'(.)\1+'), (m) => m.group(1)!);
    for (final prefix in const ['ash', 'adh', 'al', 'an', 'ar', 'as', 'at']) {
      if (s.startsWith(prefix) && s.length > prefix.length + 2) {
        s = s.substring(prefix.length);
        break;
      }
    }
    return s;
  }

  int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;

    var previousRow = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 0; i < a.length; i++) {
      final currentRow = List<int>.filled(b.length + 1, 0);
      currentRow[0] = i + 1;
      for (var j = 0; j < b.length; j++) {
        final insertCost = currentRow[j] + 1;
        final deleteCost = previousRow[j + 1] + 1;
        final replaceCost = previousRow[j] + (a[i] == b[j] ? 0 : 1);
        currentRow[j + 1] = [insertCost, deleteCost, replaceCost].reduce((x, y) => x < y ? x : y);
      }
      previousRow = currentRow;
    }
    return previousRow[b.length];
  }
}
