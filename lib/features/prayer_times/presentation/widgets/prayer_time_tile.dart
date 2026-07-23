import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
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
    final highlighted = isCurrent || isNext;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: highlighted ? AppColors.primary.withValues(alpha: 0.1) : null,
        borderRadius: BorderRadius.circular(14),
        border: isNext ? Border.all(color: AppColors.accentGold, width: 1.5) : null,
      ),
      child: Row(
        children: [
          Icon(_iconFor(name), color: highlighted ? AppColors.primary : Colors.grey, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              name.label,
              style: TextStyle(fontWeight: highlighted ? FontWeight.bold : FontWeight.w500, fontSize: 16),
            ),
          ),
          Text(
            DateFormat.jm().format(time),
            style: TextStyle(
              fontWeight: highlighted ? FontWeight.bold : FontWeight.normal,
              fontSize: 16,
              color: highlighted ? AppColors.primary : null,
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
