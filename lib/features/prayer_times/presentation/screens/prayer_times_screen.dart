import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/shimmer_box.dart';
import '../../../../core/router/app_router.dart';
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
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            locationAsync.when(
              data: (location) => Text(location.displayName, style: Theme.of(context).textTheme.titleMedium),
              loading: () => const ShimmerBox(height: 20),
              error: (_, _) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 16),
            countdownAsync.when(
              data: (countdown) => NextPrayerCountdownCard(countdown: countdown),
              loading: () => const ShimmerBox(height: 140),
              error: (error, _) => ErrorRetryView(
                message: 'Could not load prayer timings. Check your connection.',
                onRetry: () => ref.invalidate(todayTimingsProvider),
              ),
            ),
            const SizedBox(height: 20),
            todayAsync.when(
              data: (timings) {
                final countdown = countdownAsync.asData?.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HijriDateBanner(hijriDate: timings.hijriDate, gregorianDate: timings.date),
                    const SizedBox(height: 16),
                    if (timings.hijriDate.isRamadan) ...[
                      RamadanCard(timings: timings),
                      const SizedBox(height: 16),
                    ],
                    ...timings.timesByPrayer.entries.map(
                      (entry) => PrayerTimeTile(
                        name: entry.key,
                        time: entry.value,
                        isCurrent: countdown?.currentPrayer == entry.key,
                        isNext: countdown?.nextPrayer == entry.key,
                      ),
                    ),
                  ],
                );
              },
              loading: () => const ShimmerBox(height: 320),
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
