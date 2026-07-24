import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../data/search_di.dart';
import '../../domain/entities/search_result.dart';
import '../../domain/entities/surah_quick_match.dart';

enum SearchMode { translation, arabic }

/// Raw text as the user types it.
final searchQueryProvider = StateProvider<String>((ref) => '');

final searchModeProvider = StateProvider<SearchMode>((ref) => SearchMode.translation);

/// Debounces [searchQueryProvider] by 400ms so full-text search only fires
/// once typing pauses, per the "Instant Search" requirement without
/// hammering the API on every keystroke.
final debouncedSearchQueryProvider = FutureProvider<String>((ref) async {
  final query = ref.watch(searchQueryProvider);
  await Future.delayed(const Duration(milliseconds: 400));
  return query;
});

/// Full-text Ayah matches from AlQuran Cloud, keyed off the debounced query
/// and the current search mode (translation vs. Arabic edition).
final ayahSearchResultsProvider = FutureProvider<List<SearchResult>>((ref) async {
  final query = (await ref.watch(debouncedSearchQueryProvider.future)).trim();
  if (query.length < 3) return [];

  final mode = ref.watch(searchModeProvider);
  final edition = mode == SearchMode.arabic ? 'quran-uthmani' : ApiConstants.defaultTranslationEditionEn;

  final result = await ref.watch(searchQuranProvider).call(keyword: query, edition: edition);
  return result.fold((failure) => throw failure, (matches) => matches);
});

/// Surah name/number quick matches, computed synchronously and locally on
/// every keystroke (no debounce needed — it's just a static-table filter).
final surahQuickMatchesProvider = Provider<List<SurahQuickMatch>>((ref) {
  final query = ref.watch(searchQueryProvider);
  return ref.watch(getSurahQuickMatchesProvider).call(query);
});

/// Persisted search history (Hive-backed), latest first, deduplicated, and
/// capped at 20 entries by [RecentSearchesLocalDataSource]. The Hive box is
/// opened before `runApp` (see `main.dart`), so the initial read here is
/// synchronous and survives app restarts.
class RecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() => ref.watch(recentSearchesLocalDataSourceProvider).getRecentSearches();

  Future<void> add(String query) async {
    await ref.read(recentSearchesLocalDataSourceProvider).addSearch(query);
    state = ref.read(recentSearchesLocalDataSourceProvider).getRecentSearches();
  }

  Future<void> remove(String query) async {
    await ref.read(recentSearchesLocalDataSourceProvider).removeSearch(query);
    state = ref.read(recentSearchesLocalDataSourceProvider).getRecentSearches();
  }

  Future<void> clear() async {
    await ref.read(recentSearchesLocalDataSourceProvider).clearAll();
    state = const [];
  }
}

final recentSearchesNotifierProvider = NotifierProvider<RecentSearchesNotifier, List<String>>(RecentSearchesNotifier.new);
