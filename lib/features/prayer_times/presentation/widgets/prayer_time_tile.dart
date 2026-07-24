import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/prayer_name.dart';

class PrayerTimeTile extends StatelessWidget {
  final PrayerName name;
  final DateTime time;
  final bool isCurrent;
  final bool isNext;

  const PrayerTimeTile({
    super.key,
    required this.name,
    required this.time,
    this.isCurrent = false,
    this.isNext = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final highlighted = isCurrent || isNext;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: AppRadius.mdRadius,
        border: isNext ? Border.all(color: AppColors.accentGold, width: 1.5) : null,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: highlighted
                  ? AppColors.primary.withValues(alpha: 0.16)
                  : theme.colorScheme.surfaceContainerHighest,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _iconFor(name),
              color: highlighted ? AppColors.primary : theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              name.label,
              style: (highlighted ? theme.textTheme.titleMedium : theme.textTheme.bodyLarge)?.copyWith(
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            DateFormat.jm().format(time),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
              color: highlighted ? AppColors.primary : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  static IconData _iconFor(PrayerName name) => switch (name) {
        PrayerName.fajr => Icons.nightlight_round,
        PrayerName.sunrise => Icons.wb_twilight_rounded,
        PrayerName.dhuhr => Icons.wb_sunny_rounded,
        PrayerName.asr => Icons.sunny_snowing,
        PrayerName.maghrib => Icons.wb_shade_rounded,
        PrayerName.isha => Icons.bedtime_rounded,
      };
}
