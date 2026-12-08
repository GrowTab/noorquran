import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/section_header.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../prayer_times/presentation/providers/prayer_times_providers.dart';
import '../../../prayer_times/presentation/widgets/prayer_times_row.dart';
import '../../../recommended_setup/presentation/providers/recommended_setup_providers.dart';
import '../../../recommended_setup/presentation/widgets/recommended_setup_sheet.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../settings/presentation/widgets/name_setup_dialog.dart';
import '../../../surah/presentation/providers/surah_providers.dart';
import '../providers/home_providers.dart';
import '../widgets/continue_reading_card.dart';
import '../widgets/course_card.dart';
import '../widgets/daily_goal_card.dart';
import '../widgets/daily_hadith_card.dart';
import '../widgets/daily_reflection_card.dart';
import '../widgets/daily_verse_card.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../jumuah/presentation/widgets/jumuah_home_banner.dart';
import '../../../reminders/presentation/widgets/streak_card.dart';
import '../widgets/home_greeting_header.dart';
import '../widgets/quick_actions_grid.dart';
import '../widgets/surah_tile_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final settings = ref.read(settingsNotifierProvider);
      if (!settings.nameSetupPromptShown && settings.userName.isEmpty) {
        await showNameSetupDialog(context, ref);
      }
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
            padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.md, AppSpacing.xl, AppSpacing.xxl),
            children: [
              HomeTopBar(onSearch: () => context.go(AppRoutes.search)),
              const SizedBox(height: AppSpacing.xxl),
              const HomeGreetingHeader(),
              const SizedBox(height: AppSpacing.xxl),
              dailyVerse.when(
                data: (verse) => DailyVerseCard(verse: verse),
                loading: () => const AppSkeleton(height: 260),
                error: (error, _) => ErrorRetryView(
                  message: 'Could not load today\'s verse.',
                  onRetry: () => ref.invalidate(dailyVerseProvider),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              prayerCountdown.when(
                data: (countdown) {
                  final today = ref.watch(todayTimingsProvider).asData?.value;
                  if (today == null) return const AppSkeleton(height: 120);
                  return PrayerTimesRow(timings: today, countdown: countdown);
                },
                loading: () => const AppSkeleton(height: 120),
                error: (error, _) => ErrorRetryView(
                  message: 'Could not load prayer times.',
                  onRetry: () {
                    ref.invalidate(todayTimingsProvider);
                    ref.invalidate(tomorrowTimingsProvider);
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              lastRead.when(
                data: (value) => ContinueReadingCard(
                  lastRead: value,
                  onTap: () => context.pushSurah(value?.surahNumber ?? 1, ayahNumber: value?.ayahNumber),
                ),
                loading: () => const AppSkeleton(height: 90),
                error: (error, stack) => ContinueReadingCard(
                  lastRead: null,
                  onTap: () => context.pushSurah(1),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              const JumuahHomeBanner(),
              const StreakCard(),
              const SizedBox(height: AppSpacing.xxl),
              QuickActionsGrid(
                actions: [
                  //QuickAction(icon: Icons.record_voice_over_outlined, label: 'Hadith', onTap: () => context.go(AppRoutes.hadithCollections)),
                 // QuickAction(icon: Icons.school_outlined, label: 'Learn', onTap: () => context.pushLearnQuranHome()),
                  QuickAction(icon: Icons.explore_outlined, label: context.tr('Qibla'), onTap: () => context.pushQibla()),
                  QuickAction(icon: Icons.fingerprint, label: context.tr('Tasbeeh'), onTap: () => context.pushTasbih()),
                  QuickAction(icon: Icons.download_rounded, label: context.tr('Offline'), onTap: () => context.pushDownloads()),
                  QuickAction(icon: Icons.bookmark_rounded, label: context.tr('Saves'), onTap: () => context.go(AppRoutes.bookmarks)),
                ],
              ),
              const SizedBox(height: AppSpacing.xxl),
             // const DailyGoalCard(),
              const SizedBox(height: AppSpacing.xxl),
              //const CourseCard(),
              const SizedBox(height: AppSpacing.xxxl),
              recentlyPlayed.when(
                data: (surahs) => surahs.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SectionHeader(title: context.tr('Recently Played')),
                          const SizedBox(height: AppSpacing.sm),
                          _HorizontalSurahList(surahs: surahs),
                          const SizedBox(height: AppSpacing.xxxl),
                        ],
                      ),
                loading: () => const AppSkeleton(height: 150),
                error: (error, stack) => const SizedBox.shrink(),
              ),
              const SectionHeader(title: 'Popular Surahs'),
              const SizedBox(height: AppSpacing.sm),
              popularSurahs.when(
                data: (surahs) => _HorizontalSurahList(surahs: surahs),
                loading: () => const AppSkeleton(height: 150),
                error: (error, _) => ErrorRetryView(
                  message: 'Could not load Surahs. Check your connection.',
                  onRetry: () => ref.invalidate(surahListProvider),
                ),
              ),
              const SizedBox(height: AppSpacing.xxxl),
              const DailyHadithCard(),
              const SizedBox(height: AppSpacing.xxl),
              DailyReflectionCard(onOpenNotes: () => context.pushNotes()),
            ],
          ),
        ),
      ),
    );
  }
}

class _HorizontalSurahList extends ConsumerWidget {
  final List surahs;

  const _HorizontalSurahList({required this.surahs});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteNumbers = ref.watch(favoriteSurahNumbersProvider).valueOrNull ?? const <int>[];

    return SizedBox(
      height: 174,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: surahs.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) => SurahTileCard(
          surah: surahs[index],
          onTap: () => context.pushSurah(surahs[index].number),
          isFavorite: favoriteNumbers.contains(surahs[index].number),
          onToggleFavorite: () => ref.read(surahListNotifierProvider.notifier).toggleFavorite(surahs[index].number),
        ),
      ),
    );
  }
}
