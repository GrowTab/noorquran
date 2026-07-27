import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/prayer_times_di.dart';
import '../../domain/entities/calculation_method.dart';
import '../../domain/entities/madhab.dart';
import '../../domain/entities/prayer_name.dart';
import '../../domain/entities/prayer_settings.dart';

class PrayerSettingsNotifier extends Notifier<PrayerSettings> {
  @override
  PrayerSettings build() => ref.watch(getPrayerSettingsProvider).call();

  Future<void> _update(PrayerSettings Function(PrayerSettings) transform) async {
    final updated = transform(state);
    state = updated;
    await ref.read(savePrayerSettingsProvider).call(updated);
  }

  Future<void> setCalculationMethod(CalculationMethod method) => _update((s) => s.copyWith(calculationMethod: method));
  Future<void> setMadhab(Madhab madhab) => _update((s) => s.copyWith(madhab: madhab));
  Future<void> setNotifications(Map<PrayerName, PrayerNotificationSetting> notifications) =>
      _update((s) => s.copyWith(notifications: notifications));
  Future<void> setAzanEnabled(bool enabled) => _update((s) => s.copyWith(azanEnabled: enabled));
  Future<void> setAzanVolume(double volume) => _update((s) => s.copyWith(azanVolume: volume));
}

final prayerSettingsNotifierProvider = NotifierProvider<PrayerSettingsNotifier, PrayerSettings>(
  PrayerSettingsNotifier.new,
);
