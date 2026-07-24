import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/prayer_location_providers.dart';
import '../providers/prayer_times_providers.dart';
import '../widgets/hijri_date_banner.dart';
import '../widgets/next_prayer_countdown_card.dart';
import '../widgets/prayer_time_tile.dart';
import '../widgets/ramadan_card.dart';

class PrayerTimesScreen extends ConsumerWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayAsync = ref.watch(todayTimingsProvider);
    final countdownAsync = ref.watch(prayerCountdownProvider);
    final locationAsync = ref.watch(prayerLocationNotifierProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Prayer Times'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_rounded),
            tooltip: 'Monthly calendar',
            onPressed: () => context.pushPrayerCalendar(),
          ),
          IconButton(
            icon: const Icon(Icons.location_on_outlined),
            tooltip: 'Change location',
            onPressed: () => context.pushPrayerLocation(),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.pushPrayerSettings(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(todayTimingsProvider);
          ref.invalidate(tomorrowTimingsProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xxxl,
          ),
          children: [
            locationAsync.when(
              data: (location) => Row(
                children: [
                  Icon(Icons.place_rounded, size: 18, color: theme.colorScheme.onSurfaceVariant),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      location.displayName,
                      style: theme.textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              loading: () => const AppSkeleton(height: 20, width: 180),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: AppSpacing.lg),
            countdownAsync.when(
              data: (countdown) => NextPrayerCountdownCard(countdown: countdown)
                  .animate()
                  .fadeIn(duration: 300.ms)
                  .slideY(begin: 0.05, end: 0, duration: 300.ms),
              loading: () => AppSkeleton(height: 140, borderRadius: BorderRadius.circular(24)),
              error: (error, _) => ErrorRetryView(
                message: 'Could not load prayer timings. Check your connection.',
                onRetry: () => ref.invalidate(todayTimingsProvider),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            todayAsync.when(
              data: (timings) {
                final countdown = countdownAsync.asData?.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HijriDateBanner(hijriDate: timings.hijriDate, gregorianDate: timings.date),
                    const SizedBox(height: AppSpacing.lg),
                    if (timings.hijriDate.isRamadan) ...[
                      RamadanCard(timings: timings).animate().fadeIn(duration: 300.ms),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    PremiumCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: AppSpacing.sm,
                      ),
                      child: Column(
                        children: [
                          for (var i = 0; i < timings.timesByPrayer.length; i++)
                            Builder(builder: (context) {
                              final entry = timings.timesByPrayer.entries.elementAt(i);
                              return PrayerTimeTile(
                                name: entry.key,
                                time: entry.value,
                                isCurrent: countdown?.currentPrayer == entry.key,
                                isNext: countdown?.nextPrayer == entry.key,
                              )
                                  .animate()
                                  .fadeIn(duration: 250.ms, delay: (i * 40).ms)
                                  .slideY(begin: 0.05, end: 0, duration: 250.ms, delay: (i * 40).ms);
                            }),
                        ],
                      ),
                    ),
                  ],
                );
              },
              loading: () => AppSkeleton(height: 320, borderRadius: BorderRadius.circular(20)),
              error: (error, _) => ErrorRetryView(
                message: 'Could not load prayer timings.',
                onRetry: () => ref.invalidate(todayTimingsProvider),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
