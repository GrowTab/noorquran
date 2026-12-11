import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/listening_experience_di.dart';
import '../../domain/entities/listening_mode.dart';
import '../../domain/entities/listening_settings.dart';
import '../../domain/entities/reflection_duration.dart';

class ListeningSettingsNotifier extends Notifier<ListeningSettings> {
  @override
  ListeningSettings build() {
    // The translation language has ONE source of truth: the app-wide
    // setting (Settings screen, Language picker, reader, Now Playing).
    // Previously this kept its own stored copy that defaulted to English and
    // never followed those, so playback kept speaking English after the
    // user chose Urdu.
    final edition = ref.watch(settingsNotifierProvider.select((s) => s.translationEdition));
    return ref.watch(getListeningSettingsProvider).call().copyWith(translationEdition: edition);
  }

  Future<void> _update(ListeningSettings Function(ListeningSettings) transform) async {
    final updated = transform(state);
    state = updated;
    await ref.read(saveListeningSettingsProvider).call(updated);
  }

  Future<void> setMode(ListeningMode mode) => _update((s) => s.copyWith(mode: mode));
  Future<void> setTranslationEdition(String edition) async {
    await _update((s) => s.copyWith(translationEdition: edition));
    await ref.read(settingsNotifierProvider.notifier).setTranslationEdition(edition);
  }
  Future<void> setPauseBetweenArabicAndTranslation(int seconds) =>
      _update((s) => s.copyWith(pauseBetweenArabicAndTranslationSeconds: seconds));
  Future<void> setPauseBetweenAyahs(int seconds) => _update((s) => s.copyWith(pauseBetweenAyahsSeconds: seconds));
  Future<void> setReflectionDuration(ReflectionDuration duration) =>
      _update((s) => s.copyWith(reflectionDuration: duration));
}

final listeningSettingsProvider = NotifierProvider<ListeningSettingsNotifier, ListeningSettings>(
  ListeningSettingsNotifier.new,
);
