import '../entities/surah_quick_match.dart';
import '../repositories/search_repository.dart';

class GetSurahQuickMatches {
  final SearchRepository repository;

  const GetSurahQuickMatches(this.repository);

  List<SurahQuickMatch> call(String query) => repository.searchSurahsLocally(query);
}
