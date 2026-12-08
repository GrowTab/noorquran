import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../di/core_providers.dart';

enum AppLanguage {
  en,
  ur;

  Locale get locale => Locale(name);

  String get nativeName => switch (this) {
        AppLanguage.en => 'English',
        AppLanguage.ur => 'اردو',
      };
}

const String kAppLanguageKey = 'app_language';

/// Language of the device: Urdu if the phone is set to Urdu, otherwise English.
AppLanguage detectDeviceLanguage() =>
    PlatformDispatcher.instance.locale.languageCode == 'ur' ? AppLanguage.ur : AppLanguage.en;

/// The language of the app interface. Defaults to the device language and is
/// stored once the user picks one in Settings.
class AppLanguageNotifier extends Notifier<AppLanguage> {
  @override
  AppLanguage build() {
    final raw = ref.watch(settingsBoxProvider).get(kAppLanguageKey);
    if (raw is String) {
      for (final language in AppLanguage.values) {
        if (language.name == raw) return language;
      }
    }
    return detectDeviceLanguage();
  }

  Future<void> set(AppLanguage language) async {
    state = language;
    await ref.read(settingsBoxProvider).put(kAppLanguageKey, language.name);
  }
}

final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(AppLanguageNotifier.new);
