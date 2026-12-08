import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../reminders/domain/reminder_prefs.dart';
import '../../../reminders/presentation/providers/reminder_providers.dart';
import '../../domain/hijri_calendar.dart';

class IslamicCalendarScreen extends ConsumerStatefulWidget {
  const IslamicCalendarScreen({super.key});

  @override
  ConsumerState<IslamicCalendarScreen> createState() => _IslamicCalendarScreenState();
}

class _IslamicCalendarScreenState extends ConsumerState<IslamicCalendarScreen> {
  int? _year;
  int? _month;

  static const _weekdaysEn = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
  static const _weekdaysUr = ['اتوار', 'پیر', 'منگل', 'بدھ', 'جمعرات', 'جمعہ', 'ہفتہ'];

  void _shift(int delta) {
    var y = _year!, m = _month! + delta;
    if (m > 12) {
      m = 1;
      y++;
    } else if (m < 1) {
      m = 12;
      y--;
    }
    setState(() {
      _year = y;
      _month = m;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offset = ref.watch(hijriOffsetProvider);
    final lang = ref.watch(appLanguageProvider).name;
    final ur = lang == 'ur';
    final today = DateTime.now();
    final todayH = hijriFromDate(today, offsetDays: offset);
    final year = _year ?? todayH.year;
    final month = _month ?? todayH.month;
    if (_year == null) {
      _year = year;
      _month = month;
    }

    final monthNames = ur ? hijriMonthNamesUr : hijriMonthNamesEn;
    final days = daysInHijriMonth(year, month);
    final firstGregorian = dateFromHijri(HijriYmd(year, month, 1), offsetDays: offset);
    final leading = firstGregorian.weekday % 7; // Sunday first
    final monthEvents = eventsInHijriMonth(year, month, offsetDays: offset);
    final upcoming = upcomingEvents(today, horizonDays: 400, offsetDays: offset).take(6).toList();
    final weekdays = ur ? _weekdaysUr : _weekdaysEn;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Islamic Calendar'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left)),
              Column(
                children: [
                  Text('${monthNames[month - 1]} $year', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                  Text(
                    '${firstGregorian.day}/${firstGregorian.month}/${firstGregorian.year}',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
              IconButton(onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right)),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              for (final d in weekdays)
                Expanded(
                  child: Center(child: Text(d, style: theme.textTheme.labelSmall)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leading + days,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 0.85),
            itemBuilder: (context, i) {
              if (i < leading) return const SizedBox.shrink();
              final day = i - leading + 1;
              final h = HijriYmd(year, month, day);
              final date = dateFromHijri(h, offsetDays: offset);
              final isToday = h == todayH;
              final hasEvent = eventsOnHijriDay(h).isNotEmpty;
              final white = isWhiteDay(h);
              return Container(
                margin: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: isToday ? theme.colorScheme.primary : (white ? theme.colorScheme.primary.withValues(alpha: 0.10) : null),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$day',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: isToday ? theme.colorScheme.onPrimary : null,
                      ),
                    ),
                    Text(
                      '${date.day}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: (isToday ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface).withValues(alpha: 0.55),
                      ),
                    ),
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: hasEvent ? (isToday ? theme.colorScheme.onPrimary : Colors.amber.shade700) : Colors.transparent,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(context.tr('This month'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          if (monthEvents.isEmpty)
            Text(context.tr('No special days this month.'), style: theme.textTheme.bodyMedium)
          else
            for (final o in monthEvents) _EventTile(occurrence: o, language: lang),
          const SizedBox(height: AppSpacing.lg),
          Text(context.tr('Coming up'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          for (final o in upcoming) _EventTile(occurrence: o, language: lang, showDaysLeft: true),
          const SizedBox(height: AppSpacing.lg),
          Text(context.tr('Moon sighting adjustment'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            context.tr('Dates follow a calculated calendar and can differ by one day from your local moon sighting.'),
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          SegmentedButton<int>(
            segments: [
              ButtonSegment(value: -1, label: Text(context.tr('1 day earlier'))),
              ButtonSegment(value: 0, label: Text(context.tr('Calculated'))),
              ButtonSegment(value: 1, label: Text(context.tr('1 day later'))),
            ],
            selected: {offset},
            onSelectionChanged: (s) {
              final prefs = ref.read(reminderPrefsProvider);
              ref.read(reminderPrefsProvider.notifier).update(prefs.copyWith(hijriOffset: s.first));
            },
          ),
        ],
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  final EventOccurrence occurrence;
  final String language;
  final bool showDaysLeft;

  const _EventTile({required this.occurrence, required this.language, this.showDaysLeft = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final d = occurrence.date;
    final now = DateTime.now();
    final daysLeft = DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    final icon = switch (occurrence.event.kind) {
      IslamicEventKind.eid => Icons.celebration_outlined,
      IslamicEventKind.fasting => Icons.no_meals_outlined,
      IslamicEventKind.night => Icons.nights_stay_outlined,
      IslamicEventKind.other => Icons.event_outlined,
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: theme.colorScheme.primary),
      title: Text(occurrence.event.title(language)),
      subtitle: Text('${d.day}/${d.month}/${d.year}'),
      trailing: showDaysLeft
          ? Text(daysLeft == 0 ? context.tr('Today') : '$daysLeft ${context.tr('days')}', style: theme.textTheme.labelMedium)
          : null,
    );
  }
}
