import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:noor_quran/features/surah/domain/entities/surah.dart';
import 'package:noor_quran/features/surah/presentation/providers/surah_providers.dart';
import 'package:noor_quran/features/surah/presentation/screens/surah_list_screen.dart';

const _tSurahs = [
  Surah(
    number: 1,
    nameArabic: 'الفاتحة',
    nameEnglish: 'Al-Faatiha',
    nameTranslation: 'The Opening',
    revelationType: 'Meccan',
    numberOfAyahs: 7,
  ),
  Surah(
    number: 2,
    nameArabic: 'البقرة',
    nameEnglish: 'Al-Baqara',
    nameTranslation: 'The Cow',
    revelationType: 'Medinan',
    numberOfAyahs: 286,
  ),
];

void main() {
  Widget buildApp() {
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (context, state) => const SurahListScreen()),
      GoRoute(path: '/reader/:n', builder: (context, state) => const Placeholder()),
    ]);

    return ProviderScope(
      overrides: [
        surahListNotifierProvider.overrideWith(() => _FakeSurahListNotifier()),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('shows all Surahs then filters by search query', (tester) async {
    await tester.pumpWidget(buildApp());
    await tester.pumpAndSettle();

    expect(find.text('Al-Faatiha'), findsOneWidget);
    expect(find.text('Al-Baqara'), findsOneWidget);

    await tester.enterText(find.byType(SearchBar), 'baqara');
    await tester.pumpAndSettle();

    expect(find.text('Al-Faatiha'), findsNothing);
    expect(find.text('Al-Baqara'), findsOneWidget);
  });
}

class _FakeSurahListNotifier extends SurahListNotifier {
  @override
  Future<List<Surah>> build() async => _tSurahs;
}
