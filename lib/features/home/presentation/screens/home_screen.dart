import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/shimmer_box.dart';
import '../../../../core/router/app_router.dart';
import '../../../prayer_times/presentation/providers/prayer_times_providers.dart';
import '../../../prayer_times/presentation/widgets/next_prayer_countdown_card.dart';
import '../../../recommended_setup/presentation/providers/recommended_setup_providers.dart';
import '../../../recommended_setup/presentation/widgets/recommended_setup_sheet.dart';
import '../providers/home_providers.dart';
import '../widgets/continue_reading_card.dart';
import '../widgets/daily_verse_card.dart';
import '../widgets/home_greeting_header.dart';
import '../widgets/quick_actions_grid.dart';
import '../widgets/section_header.dart';
import '../widgets/surah_tile_card.dart';

/// The Home tab: greeting, continue-reading, daily verse, quick actions,
/// recently played, and popular Surahs — per the product spec.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(shouldShowRecommendedSetupProvider)) {
        showRecommendedSetupSheet(context, ref);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lastRead = ref.watch(lastReadNotifierProvider);
    final dailyVerse = ref.watch(dailyVerseProvider);
    final popularSurahs = ref.watch(popularSurahsProvider);
    final recentlyPlayed = ref.watch(recentlyPlayedProvider);
    final prayerCountdown = ref.watch(prayerCountdownProvider);

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(surahListProvider);
            ref.invalidate(dailyVerseProvider);
            ref.invalidate(lastReadNotifierProvider);
            ref.invalidate(recentlyPlayedProvider);
            ref.invalidate(todayTimingsProvider);
            ref.invalidate(tomorrowTimingsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            children: [
              const HomeGreetingHeader(),
              const SizedBox(height: 20),
              prayerCountdown.when(
                data: (countdown) => NextPrayerCountdownCard(countdown: countdown),
                loading: () => const ShimmerBox(height: 140),
                error: (error, _) => ErrorRetryView(
                  message: 'Could not load prayer times.',
                  onRetry: () {
                    ref.invalidate(todayTimingsProvider);
                    ref.invalidate(tomorrowTimingsProvider);
                  },
                ),
              ),
              const SizedBox(height: 20),
              lastRead.when(
                data: (value) => ContinueReadingCard(
                  lastRead: value,
                  onTap: () => context.pushSurah(value?.surahNumber ?? 1, ayahNumber: value?.ayahNumber),
                  onTogglePause: value == null
                      ? null
                      : () => ref.read(lastReadNotifierProvider.notifier).togglePause(),
                ),
                loading: () => const ShimmerBox(height: 110),
                error: (error, stack) => ContinueReadingCard(
                  lastRead: null,
                  onTap: () => context.pushSurah(1),
                  onTogglePause: null,
                ),
              ),
              const SizedBox(height: 20),
              dailyVerse.when(
                data: (verse) => DailyVerseCard(verse: verse),
                loading: () => const ShimmerBox(height: 180),
                error: (error, _) => ErrorRetryView(
                  message: 'Could not load today\'s verse.',
                  onRetry: () => ref.invalidate(dailyVerseProvider),
                ),
              ),
              const SizedBox(height: 24),
              const SectionHeader(title: 'Quick Actions'),
              const SizedBox(height: 12),
              QuickActionsGrid(
                actions: [
                  QuickAction(icon: Icons.menu_book_rounded, label: 'Read Quran', onTap: () => context.go(AppRoutes.quran)),
                  QuickAction(icon: Icons.grid_view_rounded, label: 'Juz', onTap: () => context.pushJuzList()),
                  QuickAction(icon: Icons.bookmark_rounded, label: 'Bookmarks', onTap: () => context.go(AppRoutes.bookmarks)),
                  QuickAction(icon: Icons.download_rounded, label: 'Downloads', onTap: () => context.pushDownloads()),
                  QuickAction(icon: Icons.search_rounded, label: 'Search', onTap: () => context.go(AppRoutes.search)),
                  QuickAction(icon: Icons.access_time_rounded, label: 'Prayer Times', onTap: () => context.pushPrayerTimes()),
                  QuickAction(icon: Icons.explore_outlined, label: 'Qibla Direction', onTap: () => context.pushQibla()),
                  QuickAction(icon: Icons.mosque_outlined, label: 'Islamic Tools', onTap: () => context.pushIslamicTools()),
                  QuickAction(icon: Icons.topic_outlined, label: 'Topics', onTap: () => context.pushTopics()),
                  QuickAction(icon: Icons.auto_stories_outlined, label: 'Quran Index', onTap: () => context.pushQuranIndex()),
                  QuickAction(icon: Icons.spellcheck_outlined, label: 'Root Words', onTap: () => context.pushRootWords()),
                  QuickAction(icon: Icons.school_outlined, label: 'Learn Quran', onTap: () => context.pushLearnQuranHome()),
                  QuickAction(icon: Icons.headphones_rounded, label: 'Listen', onTap: () => context.go(AppRoutes.quran)),
                  QuickAction(icon: Icons.settings_rounded, label: 'Settings', onTap: () => context.go(AppRoutes.settings)),
                ],
              ),
              const SizedBox(height: 24),
              recentlyPlayed.when(
                data: (surahs) => surahs.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SectionHeader(title: 'Recently Played'),
                          const SizedBox(height: 12),
                          _HorizontalSurahList(surahs: surahs),
                          const SizedBox(height: 24),
                        ],
                      ),
                loading: () => const ShimmerBox(height: 150),
                error: (error, stack) => const SizedBox.shrink(),
              ),
              const SectionHeader(title: 'Popular Surahs'),
              const SizedBox(height: 12),
              popularSurahs.when(
                data: (surahs) => _HorizontalSurahList(surahs: surahs),
                loading: () => const ShimmerBox(height: 150),
                error: (error, _) => ErrorRetryView(
                  message: 'Could not load Surahs. Check your connection.',
                  onRetry: () => ref.invalidate(surahListProvider),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HorizontalSurahList extends StatelessWidget {
  final List surahs;

  const _HorizontalSurahList({required this.surahs});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 158,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: surahs.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) => SurahTileCard(
          surah: surahs[index],
          onTap: () => context.pushSurah(surahs[index].number),
        ),
      ),
    );
  }
}
