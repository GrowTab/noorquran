import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/prayer_name.dart';
import '../../domain/entities/prayer_timings.dart';

class PrayerTimesRow extends StatelessWidget {
  final PrayerTimings timings;
  final PrayerCountdown countdown;

  const PrayerTimesRow({super.key, required this.timings, required this.countdown});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final remaining = countdown.remaining.isNegative ? Duration.zero : countdown.remaining;
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;
    final nextIn = hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';

    const shown = [PrayerName.fajr, PrayerName.dhuhr, PrayerName.asr];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Prayer Times', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text(
              'Next: ${countdown.nextPrayer.label} in $nextIn',
              style: theme.textTheme.labelMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            for (var i = 0; i < shown.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _PrayerCell(
                  name: shown[i],
                  time: timings.timesByPrayer[shown[i]]!,
                  isNext: shown[i] == countdown.nextPrayer,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _PrayerCell extends StatelessWidget {
  final PrayerName name;
  final DateTime time;
  final bool isNext;

  const _PrayerCell({required this.name, required this.time, required this.isNext});

  String get _timeLabel {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fg = isNext ? Colors.white : theme.colorScheme.onSurface;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isNext ? AppColors.primaryDark : theme.colorScheme.surface,
        borderRadius: AppRadius.lgRadius,
        boxShadow: AppShadows.subtle(dark: theme.brightness == Brightness.dark),
      ),
      child: Column(
        children: [
          Text(
            name.label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: isNext ? Colors.white.withValues(alpha: 0.8) : theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Icon(
            isNext ? Icons.alarm_rounded : Icons.wb_sunny_outlined,
            color: isNext ? AppColors.accentGold : AppColors.accentGold.withValues(alpha: 0.85),
            size: 22,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            _timeLabel,
            style: theme.textTheme.titleMedium?.copyWith(color: fg, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
