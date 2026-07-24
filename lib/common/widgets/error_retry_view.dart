import 'package:flutter/material.dart';

import '../../core/theme/app_spacing.dart';
import 'premium_button.dart';

class ErrorRetryView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const ErrorRetryView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 44, color: theme.colorScheme.error.withValues(alpha: 0.8)),
            const SizedBox(height: AppSpacing.md),
            Text(message, textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xl),
            PremiumButton(label: 'Retry', onPressed: onRetry, variant: PremiumButtonVariant.secondary),
          ],
        ),
      ),
    );
  }
}
