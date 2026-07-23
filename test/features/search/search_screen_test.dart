import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/core/network/network_info.dart';
import 'package:noor_quran/features/search/data/datasources/search_remote_datasource.dart';
import 'package:noor_quran/features/search/data/repositories/search_repository_impl.dart';
import 'package:noor_quran/features/search/data/search_di.dart';
import 'package:noor_quran/features/search/domain/entities/search_result.dart';
import 'package:noor_quran/features/search/presentation/providers/search_providers.dart';
import 'package:noor_quran/features/search/presentation/screens/search_screen.dart';

class _MockRemoteDataSource extends Mock implements SearchRemoteDataSource {}

class _MockNetworkInfo extends Mock implements NetworkInfo {}

const _tResults = [
  SearchResult(
    globalAyahNumber: 262,
    surahNumber: 2,
    surahNameEnglish: 'Al-Baqara',
    surahNameArabic: 'البقرة',
    ayahNumberInSurah: 216,
    matchedText: 'Fighting has been enjoined upon you',
  ),
];

void main() {
  Widget buildApp() {
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (context, state) => const SearchScreen()),
      GoRoute(path: '/reader/:n', builder: (context, state) => const Placeholder()),
    ]);

    return ProviderScope(
      overrides: [
        ayahSearchResultsProvider.overrideWith((ref) async => _tResults),
        searchRepositoryProvider.overrideWithValue(
          SearchRepositoryImpl(
            remoteDataSource: _MockRemoteDataSource(),
            networkInfo: _MockNetworkInfo(),
          ),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('shows a prompt before typing, then Ayah results after', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Start typing to search the Quran.'), findsOneWidget);

    await tester.enterText(find.byType(SearchBar), 'fighting');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Al-Baqara : 216'), findsOneWidget);
    final richTextMatches = find.byWidgetPredicate(
      (widget) => widget is RichText && widget.text.toPlainText().contains('Fighting has been enjoined'),
    );
    expect(richTextMatches, findsOneWidget);
  });

  testWidgets('shows a Surah quick match for a numeric query', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(SearchBar), '2');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Al-Baqara'), findsOneWidget);
  });
}
