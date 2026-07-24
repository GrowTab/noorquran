import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/hijri_date.dart';

class HijriDateBanner extends StatelessWidget {
  final HijriDate hijriDate;
  final DateTime gregorianDate;

  const HijriDateBanner({super.key, required this.hijriDate, required this.gregorianDate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.event_rounded, size: 16, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.xs),
            Text(
              DateFormat.yMMMMd().format(gregorianDate),
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
        Text(
          hijriDate.formatted,
          style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
        ),
      ],
    );
  }
}
