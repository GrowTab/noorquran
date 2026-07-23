import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/prayer_name.dart';
import '../../domain/entities/prayer_timings.dart';
import 'gradient_card.dart';

/// Hero card: next prayer name + live countdown, matching the
/// Muslim-Pro-style premium emerald/gold gradient look.
class NextPrayerCountdownCard extends StatelessWidget {
  final PrayerCountdown countdown;

  const NextPrayerCountdownCard({super.key, required this.countdown});

  @override
  Widget build(BuildContext context) {
    final remaining = countdown.remaining.isNegative ? Duration.zero : countdown.remaining;
    final hours = remaining.inHours;
    final minutes = remaining.inMinutes % 60;

    return GradientCard(
      colors: [AppColors.primary, AppColors.accentGold.withValues(alpha: 0.85)],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            countdown.currentPrayer != null ? 'Current: ${countdown.currentPrayer!.label}' : 'Upcoming',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, letterSpacing: 0.4),
          ),
          const SizedBox(height: 8),
          Text(
            countdown.nextPrayer.label,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${hours}h ${minutes}m remaining',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          if (countdown.isNextDayWrap) ...[
            const SizedBox(height: 4),
            const Text('Tomorrow', style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ],
      ),
    );
  }
}
