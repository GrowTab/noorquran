import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/prayer_timings.dart';
import 'gradient_card.dart';

/// Shown only when the active Hijri month is Ramadan — surfaces Imsak and
/// Iftar (Maghrib) times directly from the AlAdhan payload.
class RamadanCard extends StatelessWidget {
  final PrayerTimings timings;

  const RamadanCard({super.key, required this.timings});

  @override
  Widget build(BuildContext context) {
    return GradientCard(
      colors: const [AppColors.accentGold, Color(0xFF8A6A28)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ramadan Mubarak', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _TimeColumn(label: 'Imsak', time: timings.imsak),
              _TimeColumn(label: 'Iftar', time: timings.iftar),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeColumn extends StatelessWidget {
  final String label;
  final DateTime time;

  const _TimeColumn({required this.label, required this.time});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 13)),
        Text(DateFormat.jm().format(time), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      ],
    );
  }
}
