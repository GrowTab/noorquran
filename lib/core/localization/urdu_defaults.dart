import 'dart:ui' show PlatformDispatcher;

import 'package:hive/hive.dart';

import '../../features/settings/data/models/app_settings_model.dart';

const String urduTranslationEdition = 'ur.jalandhry';

const String _kFirstRunDone = 'urdu_first_run_defaults_done';
const String _kAppSettingsKey = 'app_settings';

/// True for phones set to Urdu or located in Pakistan.
bool deviceSuggestsUrdu() {
  final locale = PlatformDispatcher.instance.locale;
  return locale.languageCode == 'ur' || locale.countryCode == 'PK';
}

/// On a fresh install on an Urdu or Pakistan phone, start with the Urdu
/// translation. Existing installs already have saved settings and are never
/// changed behind the user's back; they can switch in Settings instead.
Future<void> applyFirstRunUrduDefaults(Box settingsBox) async {
  if (settingsBox.get(_kFirstRunDone) == true) return;
  await settingsBox.put(_kFirstRunDone, true);

  final isFreshInstall = settingsBox.get(_kAppSettingsKey) == null;
  if (isFreshInstall && deviceSuggestsUrdu()) {
    await settingsBox.put(
      _kAppSettingsKey,
      const AppSettingsModel(translationEdition: urduTranslationEdition).toJson(),
    );
  }
}
