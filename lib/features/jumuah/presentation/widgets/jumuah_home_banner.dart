import 'package:flutter/material.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/jumuah_utils.dart';

/// Only visible on Fridays.
class JumuahHomeBanner extends StatelessWidget {
  const JumuahHomeBanner({super.key});

  @override
  Widget build(BuildContext context) {
    if (!isFriday(DateTime.now())) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: PremiumCard(
        padding: const EdgeInsets.all(AppSpacing.md),
        onTap: () => context.pushJumuah(),
        child: Row(
          children: [
            Icon(Icons.mosque_outlined, color: theme.colorScheme.primary, size: 30),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('Jumuah Mubarak'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  Text(context.tr('Al Kahf, durood and your Friday checklist'), style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
