import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/location_mode.dart';
import '../../domain/entities/prayer_location.dart';
import '../providers/prayer_location_providers.dart';

/// Manual location entry (city/country as free-form lat/lng in this MVP —
/// AlAdhan's `timingsByCity` isn't wired for geocoding here, so the user
/// enters coordinates directly or uses "Use GPS").
class LocationPickerScreen extends ConsumerStatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  ConsumerState<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends ConsumerState<LocationPickerScreen> {
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();
  final _latController = TextEditingController();
  final _lngController = TextEditingController();

  @override
  void dispose() {
    _cityController.dispose();
    _countryController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(prayerLocationNotifierProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Location')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            locationAsync.when(
              data: (location) => Text('Current: ${location.displayName}'),
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => const Text('Location unavailable'),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.my_location_rounded),
              label: const Text('Use My Current Location (GPS)'),
              onPressed: () => ref.read(prayerLocationNotifierProvider.notifier).refreshFromGps(),
            ),
            const SizedBox(height: 24),
            const Text('Or enter manually:'),
            const SizedBox(height: 12),
            TextField(controller: _cityController, decoration: const InputDecoration(labelText: 'City')),
            const SizedBox(height: 8),
            TextField(controller: _countryController, decoration: const InputDecoration(labelText: 'Country')),
            const SizedBox(height: 8),
            TextField(
              controller: _latController,
              decoration: const InputDecoration(labelText: 'Latitude'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _lngController,
              decoration: const InputDecoration(labelText: 'Longitude'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () async {
                final lat = double.tryParse(_latController.text);
                final lng = double.tryParse(_lngController.text);
                if (lat == null || lng == null) return;
                var city = _cityController.text.isEmpty ? null : _cityController.text;
                var country = _countryController.text.isEmpty ? null : _countryController.text;
                if (city == null && country == null) {
                  final placemark = await ref.read(prayerLocationServiceProvider).reverseGeocode(lat, lng);
                  city = placemark?.$1;
                  country = placemark?.$2;
                }
                await ref.read(prayerLocationNotifierProvider.notifier).setManualLocation(
                      PrayerLocation(mode: LocationMode.manual, latitude: lat, longitude: lng, city: city, country: country),
                    );
                if (context.mounted) Navigator.of(context).pop();
              },
              child: const Text('Save Location'),
            ),
          ],
        ),
      ),
    );
  }
}
