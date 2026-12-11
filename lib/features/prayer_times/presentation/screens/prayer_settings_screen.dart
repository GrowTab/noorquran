import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../domain/entities/calculation_method.dart';
import '../../domain/entities/madhab.dart';
import '../../domain/entities/prayer_name.dart';
import '../providers/prayer_settings_providers.dart';

class PrayerSettingsScreen extends ConsumerStatefulWidget {
  const PrayerSettingsScreen({super.key});

  @override
  ConsumerState<PrayerSettingsScreen> createState() => _PrayerSettingsScreenState();
}

class _PrayerSettingsScreenState extends ConsumerState<PrayerSettingsScreen> {
  final AudioPlayer _testPlayer = AudioPlayer();
  bool _isTestPlaying = false;

  @override
  void dispose() {
    _testSub?.cancel();
    _testPlayer.dispose();
    super.dispose();
  }

  StreamSubscription<PlayerState>? _testSub;

  @override
  void initState() {
    super.initState();
    // One listener for the screen's lifetime (it used to add a new, never
    // cancelled listener on every tap).
    _testSub = _testPlayer.playerStateStream.listen((state) {
      if (state.processingState == ProcessingState.completed && mounted) {
        setState(() => _isTestPlaying = false);
      }
    });
  }

  Future<void> _toggleTestAzan(double volume) async {
    if (_isTestPlaying) {
      await _testPlayer.stop();
      if (mounted) setState(() => _isTestPlaying = false);
      return;
    }

    try {
      await _testPlayer.setVolume(volume);
      await _testPlayer.setAsset('assets/audio/azan.mp3');
      if (!mounted) return;
      setState(() => _isTestPlaying = true);
      unawaited(_testPlayer.play());
    } catch (_) {
      if (!mounted) return;
      setState(() => _isTestPlaying = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add assets/audio/azan.mp3 to enable Azan playback.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
          Text('Azan', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Play Azan at prayer time'),
            subtitle: const Text('Uses the Azan as the prayer notification sound'),
            value: settings.azanEnabled,
            onChanged: (enabled) => notifier.setAzanEnabled(enabled),
          ),
          Opacity(
            opacity: settings.azanEnabled ? 1 : 0.4,
            child: IgnorePointer(
              ignoring: !settings.azanEnabled,
              child: Row(
                children: [
                  const Icon(Icons.volume_down),
                  Expanded(
                    child: Slider(
                      value: settings.azanVolume,
                      onChanged: (v) => notifier.setAzanVolume(v),
                    ),
                  ),
                  const Icon(Icons.volume_up),
                ],
              ),
            ),
          ),
          Text(
            'Volume applies to the preview below. The actual Azan notification follows your '
            "device's notification/alarm volume.",
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: settings.azanEnabled ? () => _toggleTestAzan(settings.azanVolume) : null,
            icon: Icon(_isTestPlaying ? Icons.stop : Icons.play_arrow),
            label: Text(_isTestPlaying ? 'Stop' : 'Test Azan'),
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
