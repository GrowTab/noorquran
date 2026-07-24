import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/settings_di.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/app_theme_mode.dart';

/// Single source of truth for user preferences, persisted to Hive on every
/// change. Reader, Juz Reader, and Audio seed their own session state
/// (font size, translation edition, reciter) from [SettingsNotifier.build]
/// so a choice made here survives an app restart.
class SettingsNotifier extends Notifier<AppSettings> {
  @override
  AppSettings build() => ref.watch(getAppSettingsProvider).call();

  Future<void> _update(AppSettings Function(AppSettings) transform) async {
    final updated = transform(state);
    state = updated;
    await ref.read(saveAppSettingsProvider).call(updated);
  }

  Future<void> setThemeMode(AppThemeMode mode) => _update((s) => s.copyWith(themeMode: mode));
  Future<void> setArabicFontSize(double size) => _update((s) => s.copyWith(arabicFontSize: size));
  Future<void> setLineHeight(double height) => _update((s) => s.copyWith(lineHeight: height));
  Future<void> setShowTranslation(bool value) => _update((s) => s.copyWith(showTranslation: value));
  Future<void> setShowVerseNumbers(bool value) => _update((s) => s.copyWith(showVerseNumbers: value));
  Future<void> setShowWordMeanings(bool value) => _update((s) => s.copyWith(showWordMeanings: value));
  Future<void> setTranslationEdition(String edition) => _update((s) => s.copyWith(translationEdition: edition));
  Future<void> setReciterEdition(String edition) => _update((s) => s.copyWith(reciterEdition: edition));

  Future<void> setUserName(String name) => _update((s) => s.copyWith(userName: name.trim()));

  Future<void> markNameSetupPromptShown() => _update((s) => s.copyWith(nameSetupPromptShown: true));

  /// Replaces the profile picture, deleting the previously stored file (if
  /// any) so old photos never linger on disk.
  Future<void> setProfileImagePath(String newPath) async {
    final previousPath = state.profileImagePath;
    await _update((s) => s.copyWith(profileImagePath: newPath));
    if (previousPath != null && previousPath != newPath) {
      final oldFile = File(previousPath);
      if (await oldFile.exists()) await oldFile.delete();
    }
  }

  Future<void> removeProfileImage() async {
    final previousPath = state.profileImagePath;
    await _update((s) => s.copyWith(clearProfileImagePath: true));
    if (previousPath != null) {
      final oldFile = File(previousPath);
      if (await oldFile.exists()) await oldFile.delete();
    }
  }
}

final settingsNotifierProvider = NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
