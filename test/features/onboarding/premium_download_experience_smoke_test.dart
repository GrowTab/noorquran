import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/downloads/domain/entities/download_status.dart';
import 'package:noor_quran/features/downloads/presentation/providers/downloads_providers.dart';
import 'package:noor_quran/features/onboarding/presentation/widgets/premium_download_experience.dart';

class _FixedDownloadsNotifier extends DownloadsNotifier {
  _FixedDownloadsNotifier(this.initial);
  final DownloadStatus initial;

  @override
  DownloadStatus build() => initial;
}

void main() {
  testWidgets('PremiumDownloadExperience survives rapid progress/network churn without crashing', (tester) async {
    final container = ProviderContainer(overrides: [
      downloadsNotifierProvider.overrideWith(() => _FixedDownloadsNotifier(const DownloadStatus())),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: PremiumDownloadExperience(onComplete: () {})),
      ),
    );
    await tester.pump();

    final notifier = container.read(downloadsNotifierProvider.notifier);

    for (var i = 1; i <= 30; i++) {
      final waiting = i % 5 == 0;
      notifier.state = notifier.state.copyWith(
        isDownloading: true,
        isWaitingForNetwork: waiting,
        completedSurahs: i,
        totalSurahs: 114,
        downloadedBytes: i * 10000,
        totalBytes: 114 * 10000,
        currentSurahName: 'Surah $i',
      );
      await tester.pump(const Duration(milliseconds: 120));
    }

    notifier.state = DownloadStatus(
      isComplete: true,
      completedSurahs: 114,
      totalSurahs: 114,
      downloadedTranslationEdition: 'en.sahih',
      completedAt: DateTime.now(),
      downloadedBytes: 114 * 10000,
      totalBytes: 114 * 10000,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(tester.takeException(), isNull);
    expect(find.text('Quran Ready'), findsOneWidget);
  });

  testWidgets('abruptly navigating away mid-animation does not crash on a later frame', (tester) async {
    final container = ProviderContainer(overrides: [
      downloadsNotifierProvider.overrideWith(() => _FixedDownloadsNotifier(const DownloadStatus())),
    ]);
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(home: PremiumDownloadExperience(onComplete: () {})),
      ),
    );
    await tester.pump();

    final notifier = container.read(downloadsNotifierProvider.notifier);
    notifier.state = notifier.state.copyWith(
      isDownloading: true,
      completedSurahs: 5,
      totalSurahs: 114,
      downloadedBytes: 50000,
      totalBytes: 1140000,
      currentSurahName: 'Al-Maaida',
    );
    // Let the shimmer sweep and progress fill animations start ticking, but
    // don't let them settle — this mirrors GoRouter.go() firing while the
    // screen is still mid-animation.
    await tester.pump(const Duration(milliseconds: 200));

    // Simulate an abrupt route replacement (GoRouter.go(AppRoutes.home)):
    // the whole PremiumDownloadExperience subtree is torn down in one frame.
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: Scaffold(body: Center(child: Text('Home')))),
      ),
    );
    await tester.pump();

    // Simulate the user interacting on the next screen a couple seconds
    // later (e.g. typing/saving a name), which pumps further frames — this
    // is where a stray ticker on a disposed render object would previously
    // have thrown 'renderObject.child == child'.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(tester.takeException(), isNull);
    expect(find.text('Home'), findsOneWidget);
  });
}
