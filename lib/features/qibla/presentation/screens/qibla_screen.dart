import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../core/theme/app_colors.dart';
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CompassDial(headingDegrees: headingDegrees, qiblaBearingDegrees: bearingDegrees),
        const SizedBox(height: 24),
        Text(
          '${bearingDegrees.toStringAsFixed(1)}°',
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.primary),
        ),
        const SizedBox(height: 4),
        Text(
          distanceKm != null ? '${distanceKm!.toStringAsFixed(0)} km to the Kaaba' : 'Direction to the Kaaba',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        if (compassUnavailable) ...[
          const SizedBox(height: 12),
          const Text('Compass sensor unavailable on this device.', style: TextStyle(color: AppColors.error)),
        ],
      ],
    );
  }
}
