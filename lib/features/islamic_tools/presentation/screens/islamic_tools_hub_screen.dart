import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

class IslamicToolsHubScreen extends StatelessWidget {
  const IslamicToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tiles = <(IconData, String, String, VoidCallback)>[
      (Icons.auto_awesome_outlined, '99 Names of Allah', 'Asma-ul-Husna', () => context.pushDivineNames()),
      (Icons.fingerprint, 'Tasbih Counter', 'Digital dhikr counter', () => context.pushTasbih()),
      (Icons.wb_sunny_outlined, 'Morning Azkar', 'Start your day right', () => context.pushAzkar('morning')),
      (Icons.nights_stay_outlined, 'Evening Azkar', 'End your day right', () => context.pushAzkar('evening')),
      (Icons.volunteer_activism_outlined, 'Daily Duas', 'Supplications for daily life', () => context.pushAzkar('dailyDua')),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Islamic Tools')),
      body: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: tiles.length,
        itemBuilder: (context, index) {
          final (icon, title, subtitle, onTap) = tiles[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: PremiumCard(
              padding: const EdgeInsets.all(AppSpacing.md),
              onTap: onTap,
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHigh,
                      borderRadius: AppRadius.mdRadius,
                    ),
                    child: Icon(icon, color: theme.colorScheme.primary, size: 24),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: theme.colorScheme.outline),
                ],
              ),
            ),
          ).animate().fadeIn(duration: 300.ms, delay: (40 * index).ms).slideY(begin: 0.05, end: 0);
        },
      ),
    );
  }
}
