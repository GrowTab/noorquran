import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/search_di.dart';
import '../../domain/entities/search_result.dart';
import '../../domain/entities/surah_quick_match.dart';

enum SearchMode { translation, arabic }

final searchQueryProvider = StateProvider<String>((ref) => '');

final searchModeProvider = StateProvider<SearchMode>((ref) => SearchMode.translation);

final debouncedSearchQueryProvider = FutureProvider<String>((ref) async {
  final query = ref.watch(searchQueryProvider);
  await Future.delayed(const Duration(milliseconds: 400));
  return query;
});

final ayahSearchResultsProvider = FutureProvider<List<SearchResult>>((ref) async {
  final query = (await ref.watch(debouncedSearchQueryProvider.future)).trim();
  if (query.length < 3) return [];

  final mode = ref.watch(searchModeProvider);
  // Search the translation the user actually reads (e.g. Urdu), not always
  // English.
  final translationEdition = ref.watch(settingsNotifierProvider.select((s) => s.translationEdition));
  final edition = mode == SearchMode.arabic ? 'quran-uthmani' : translationEdition;

  final result = await ref.watch(searchQuranProvider).call(keyword: query, edition: edition);
  return result.fold((failure) => throw failure, (matches) => matches);
});

final surahQuickMatchesProvider = Provider<List<SurahQuickMatch>>((ref) {
  final query = ref.watch(searchQueryProvider);
  return ref.watch(getSurahQuickMatchesProvider).call(query);
});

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
