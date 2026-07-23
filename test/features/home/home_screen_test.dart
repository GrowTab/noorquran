import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/home/domain/entities/daily_verse.dart';
import 'package:noor_quran/features/home/domain/entities/last_read.dart';
import 'package:noor_quran/features/home/domain/entities/surah_summary.dart';
import 'package:noor_quran/features/home/presentation/providers/home_providers.dart';
import 'package:noor_quran/features/home/presentation/screens/home_screen.dart';

class _FakeLastReadNotifier extends LastReadNotifier {
  @override
  Future<LastRead?> build() async => null;
}

const _tSurahs = [
  SurahSummary(
    number: 1,
    nameArabic: 'الفاتحة',
    nameEnglish: 'Al-Faatiha',
    nameTranslation: 'The Opening',
    revelationType: 'Meccan',
    numberOfAyahs: 7,
  ),
];

const _tVerse = DailyVerse(
  surahNumber: 1,
  surahNameEnglish: 'Al-Faatiha',
  ayahNumberInSurah: 1,
  arabicText: 'بِسْمِ اللَّهِ',
  translationText: 'In the name of Allah',
);

void main() {
  testWidgets('HomeScreen renders greeting, daily verse and popular surahs', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          surahListProvider.overrideWith((ref) async => _tSurahs),
          dailyVerseProvider.overrideWith((ref) async => _tVerse),
          lastReadNotifierProvider.overrideWith(_FakeLastReadNotifier.new),
          recentlyPlayedProvider.overrideWith((ref) async => []),
        ],
        child: const MaterialApp(home: HomeScreen()),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Start Reading'), findsOneWidget);
    expect(find.textContaining('In the name of Allah'), findsOneWidget);
    // ignore: avoid_print
    print(tester.takeException());
    // ignore: avoid_print
    print(tester.widgetList<Text>(find.byType(Text)).map((t) => t.data).toList());
    expect(find.text('Quick Actions'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Popular Surahs'),
      find.byType(ListView).first,
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();

    expect(find.text('Al-Faatiha'), findsWidgets);
  });
}
