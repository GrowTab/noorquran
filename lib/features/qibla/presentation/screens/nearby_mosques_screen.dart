import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/nearby_mosques_service.dart';
import '../providers/nearby_mosques_providers.dart';

String _distanceLabel(double meters) =>
    meters < 1000 ? '${meters.round()} m' : '${(meters / 1000).toStringAsFixed(1)} km';

const _compassNames = ['N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW'];
String _compassName(double bearing) => _compassNames[((bearing + 22.5) % 360 ~/ 45)];

class NearbyMosquesScreen extends ConsumerWidget {
  const NearbyMosquesScreen({super.key});

  Future<void> _openMaps(BuildContext context, Mosque m) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${m.latitude},${m.longitude}&travelmode=walking',
    );
    var opened = false;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('Could not open maps.'))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mosques = ref.watch(nearbyMosquesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('Nearby Mosques')),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.invalidate(nearbyMosquesProvider)),
        ],
      ),
      body: mosques.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => ErrorRetryView(
          message: context.tr('Could not find mosques. Check location permission and internet, then try again.'),
          onRetry: () => ref.invalidate(nearbyMosquesProvider),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Text(
                  context.tr('No mosques found within 3 km in the map data. The map may be incomplete in your area.'),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: list.length + 1,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, i) {
              if (i == list.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Text(
                    context.tr('Map data from OpenStreetMap contributors.'),
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                  ),
                );
              }
              final m = list[i];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.mosque_outlined, color: theme.colorScheme.primary),
                title: Text(m.name == 'Mosque' ? context.tr('Mosque') : m.name),
                subtitle: Text('${_distanceLabel(m.distanceMeters)}  ·  ${_compassName(m.bearingDegrees)}'),
                trailing: const Icon(Icons.directions_walk_rounded),
                onTap: () => _openMaps(context, m),
              );
            },
          );
        },
      ),
    );
  }
}
