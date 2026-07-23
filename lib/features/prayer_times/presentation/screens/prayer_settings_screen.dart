import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/calculation_method.dart';
import '../../domain/entities/madhab.dart';
import '../../domain/entities/prayer_name.dart';
import '../providers/prayer_settings_providers.dart';

class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(prayerSettingsNotifierProvider);
    final notifier = ref.read(prayerSettingsNotifierProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Prayer Settings')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Calculation Method', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          DropdownButtonFormField<CalculationMethod>(
            initialValue: settings.calculationMethod,
            isExpanded: true,
            items: CalculationMethod.values
                .map((m) => DropdownMenuItem(value: m, child: Text(m.label, overflow: TextOverflow.ellipsis)))
                .toList(),
            onChanged: (m) {
              if (m != null) notifier.setCalculationMethod(m);
            },
          ),
          const SizedBox(height: 24),
          Text('Madhab (Asr Calculation)', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SegmentedButton<Madhab>(
            segments: Madhab.values.map((m) => ButtonSegment(value: m, label: Text(m.label))).toList(),
            selected: {settings.madhab},
            onSelectionChanged: (selection) => notifier.setMadhab(selection.first),
          ),
          const SizedBox(height: 24),
          Text('Notifications', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...PrayerName.values.where((n) => n.isObligatory).map((name) {
            final config = settings.notifications[name]!;
            return SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(name.label),
              subtitle: Text(config.offsetMinutes == 0 ? 'At prayer time' : '${config.offsetMinutes} min before'),
              value: config.enabled,
              onChanged: (enabled) {
                final updated = Map.of(settings.notifications);
                updated[name] = config.copyWith(enabled: enabled);
                notifier.setNotifications(updated);
              },
            );
          }),
        ],
      ),
    );
  }
}
