import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/listening_experience_di.dart';
import '../../domain/entities/listening_mode.dart';
import '../../domain/entities/listening_settings.dart';
import '../../domain/entities/reflection_duration.dart';

/// Global Premium Listening Experience preferences, persisted to Hive on
/// every change and restored on app launch — mirrors [SettingsNotifier]'s
/// pattern for the app's other persisted preferences.
class ListeningSettingsNotifier extends Notifier<ListeningSettings> {
  @override
  ListeningSettings build() => ref.watch(getListeningSettingsProvider).call();

  Future<void> _update(ListeningSettings Function(ListeningSettings) transform) async {
    final updated = transform(state);
    state = updated;
    await ref.read(saveListeningSettingsProvider).call(updated);
  }

  Future<void> setMode(ListeningMode mode) => _update((s) => s.copyWith(mode: mode));
  Future<void> setTranslationEdition(String edition) => _update((s) => s.copyWith(translationEdition: edition));
  Future<void> setPauseBetweenArabicAndTranslation(int seconds) =>
      _update((s) => s.copyWith(pauseBetweenArabicAndTranslationSeconds: seconds));
  Future<void> setPauseBetweenAyahs(int seconds) => _update((s) => s.copyWith(pauseBetweenAyahsSeconds: seconds));
  Future<void> setReflectionDuration(ReflectionDuration duration) =>
      _update((s) => s.copyWith(reflectionDuration: duration));
  Future<void> setPreferredNarratorVoiceId(String? voiceId) =>
      _update((s) => ListeningSettings(
            mode: s.mode,
            translationEdition: s.translationEdition,
            pauseBetweenArabicAndTranslationSeconds: s.pauseBetweenArabicAndTranslationSeconds,
            pauseBetweenAyahsSeconds: s.pauseBetweenAyahsSeconds,
            reflectionDuration: s.reflectionDuration,
            preferredNarratorVoiceId: voiceId,
          ));
}

final listeningSettingsProvider = NotifierProvider<ListeningSettingsNotifier, ListeningSettings>(
  ListeningSettingsNotifier.new,
);
