import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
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
          Row(
            children: [
              const Icon(Icons.nightlight_round, color: Colors.white, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Ramadan Mubarak',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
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
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          DateFormat.jm().format(time),
          style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
