import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/qibla_providers.dart';
import '../widgets/calibration_sheet.dart';
import '../widgets/compass_dial.dart';

class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final directionAsync = ref.watch(qiblaDirectionProvider);
    final headingAsync = ref.watch(compassHeadingProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Qibla Direction'),
        actions: [
          IconButton(
            tooltip: 'AR view',
            icon: const Icon(Icons.view_in_ar_rounded),
            onPressed: () => context.pushArQibla(),
          ),
          IconButton(
            tooltip: 'Nearby mosques',
            icon: const Icon(Icons.place_outlined),
            onPressed: () => context.pushNearbyMosques(),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () => CalibrationSheet.show(context),
          ),
        ],
      ),
      body: Center(
        child: directionAsync.when(
          data: (direction) => headingAsync.when(
            data: (event) {
              final heading = event.heading ?? 0;
              return _QiblaContent(headingDegrees: heading, bearingDegrees: direction.bearingDegrees, distanceKm: direction.distanceKm);
            },
            loading: () => const CircularProgressIndicator(),
            error: (_, _) => const _QiblaContent(headingDegrees: 0, bearingDegrees: 0, distanceKm: null, compassUnavailable: true),
          ),
          loading: () => const CircularProgressIndicator(),
          error: (error, _) => ErrorRetryView(
            message: 'Could not determine your location for Qibla. Check location permission and try again.',
            onRetry: () => ref.invalidate(qiblaDirectionProvider),
          ),
        ),
      ),
    );
  }
}

class _QiblaContent extends StatelessWidget {
  final double headingDegrees;
  final double bearingDegrees;
  final double? distanceKm;
  final bool compassUnavailable;

  const _QiblaContent({
    required this.headingDegrees,
    required this.bearingDegrees,
    required this.distanceKm,
    this.compassUnavailable = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CompassDial(headingDegrees: headingDegrees, qiblaBearingDegrees: bearingDegrees)
              .animate()
              .fadeIn(duration: 400.ms)
              .scale(begin: const Offset(0.94, 0.94), curve: Curves.easeOutCubic),
          const SizedBox(height: AppSpacing.xl),
          PremiumCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl, vertical: AppSpacing.lg),
            child: Column(
              children: [
                Text(
                  '${bearingDegrees.toStringAsFixed(1)}°',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  distanceKm != null ? '${distanceKm!.toStringAsFixed(0)} km to the Kaaba' : 'Direction to the Kaaba',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                if (compassUnavailable) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Compass sensor unavailable on this device.',
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.error),
                  ),
                ],
              ],
            ),
          ).animate().fadeIn(duration: 400.ms, delay: 120.ms).moveY(begin: 12, end: 0, curve: Curves.easeOutCubic),
        ],
      ),
    );
  }
}
