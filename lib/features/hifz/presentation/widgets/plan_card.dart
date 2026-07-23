import 'package:flutter/material.dart';

import '../../domain/entities/memorization_plan.dart';

/// A single Memorization Plan card with its completion progress.
class PlanCard extends StatelessWidget {
  final MemorizationPlan plan;
  final double progress;
  final VoidCallback onTap;

  const PlanCard({super.key, required this.plan, required this.progress, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${plan.surahNameEnglish} : ${plan.startAyah}-${plan.endAyah}',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text('Daily target: ${plan.dailyTargetAyahs} Ayahs', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: progress, minHeight: 8),
              ),
              const SizedBox(height: 6),
              Text('${(progress * 100).toStringAsFixed(0)}% memorized', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
