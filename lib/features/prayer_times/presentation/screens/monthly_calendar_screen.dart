import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/shimmer_box.dart';
import '../../../../core/services/pdf_export_service.dart';
import '../providers/prayer_location_providers.dart';
import '../providers/prayer_times_providers.dart';

final _selectedMonthProvider = StateProvider<DateTime>((ref) => DateTime(DateTime.now().year, DateTime.now().month));

class MonthlyCalendarScreen extends ConsumerWidget {
  const MonthlyCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = ref.watch(_selectedMonthProvider);
    final monthlyAsync = ref.watch(monthlyTimingsProvider((year: selectedMonth.year, month: selectedMonth.month)));
    final locationAsync = ref.watch(prayerLocationNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat.yMMMM().format(selectedMonth)),
        actions: [
          IconButton(
            icon: const Icon(Icons.chevron_left_rounded),
            onPressed: () => ref.read(_selectedMonthProvider.notifier).state =
                DateTime(selectedMonth.year, selectedMonth.month - 1),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right_rounded),
            onPressed: () => ref.read(_selectedMonthProvider.notifier).state =
                DateTime(selectedMonth.year, selectedMonth.month + 1),
          ),
          monthlyAsync.maybeWhen(
            data: (timings) => IconButton(
              icon: const Icon(Icons.ios_share_rounded),
              tooltip: 'Export / Share PDF',
              onPressed: () async {
                final locationName = locationAsync.asData?.value.displayName ?? '';
                await const PdfExportService().shareMonthlyCalendar(
                  timings: timings,
                  monthLabel: DateFormat.yMMMM().format(selectedMonth),
                  locationLabel: locationName,
                );
              },
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: monthlyAsync.when(
        data: (timings) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: timings.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final day = timings[index];
            return ListTile(
              leading: SizedBox(width: 36, child: Text('${day.date.day}', style: const TextStyle(fontWeight: FontWeight.bold))),
              title: Text(DateFormat.jm().format(day.fajr)),
              subtitle: Text(
                'Dhuhr ${DateFormat.jm().format(day.dhuhr)}  •  Asr ${DateFormat.jm().format(day.asr)}  •  '
                'Maghrib ${DateFormat.jm().format(day.maghrib)}  •  Isha ${DateFormat.jm().format(day.isha)}',
              ),
            );
          },
        ),
        loading: () => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: 8,
          itemBuilder: (_, _) => const Padding(padding: EdgeInsets.only(bottom: 8), child: ShimmerBox(height: 48)),
        ),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load the monthly calendar.',
          onRetry: () => ref.invalidate(monthlyTimingsProvider((year: selectedMonth.year, month: selectedMonth.month))),
        ),
      ),
    );
  }
}
