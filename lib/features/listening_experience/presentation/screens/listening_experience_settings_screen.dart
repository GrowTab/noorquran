import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../translations/domain/entities/translation_edition.dart';
import '../../../translations/presentation/providers/translation_providers.dart';
import '../../data/listening_experience_di.dart';
import '../../domain/entities/listening_mode.dart';
import '../../domain/entities/reflection_duration.dart';
import '../../domain/entities/tts_narrator.dart';
import '../providers/listening_settings_providers.dart';

/// The available on-device voices for [languageCode], fetched fresh each
/// time the family key (translation language) changes.
final _narratorVoicesProvider = FutureProvider.family<List<Map<String, String>>, String>((ref, languageCode) {
  return ref.watch(translationSpeechDataSourceProvider).availableVoicesFor(languageCode);
});

/// Lets the user pick a Listening Mode and tune the pauses/reflection/
/// translation-language settings that drive it. Every choice here is
/// persisted immediately via [listeningSettingsProvider] and applied on the
/// next Ayah played through the Listening Experience.
class ListeningExperienceSettingsScreen extends ConsumerWidget {
  const ListeningExperienceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(listeningSettingsProvider);
    final notifier = ref.read(listeningSettingsProvider.notifier);
    final translations = ref.watch(availableTranslationsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Listening Experience')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Listening Mode', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final mode in ListeningMode.values)
            RadioListTile<ListeningMode>(
              contentPadding: EdgeInsets.zero,
              title: Text(mode.title),
              subtitle: Text(mode.description),
              value: mode,
              groupValue: settings.mode,
              onChanged: (value) {
                if (value != null) notifier.setMode(value);
              },
            ),
          const SizedBox(height: 16),

          Text('Translation Language', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: settings.translationEdition,
            decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
            items: [
              for (final t in translations) DropdownMenuItem(value: t.identifier, child: Text('${t.name} (${t.language})')),
            ],
            onChanged: (value) {
              if (value != null) notifier.setTranslationEdition(value);
            },
          ),
          const SizedBox(height: 24),

          Text('Pauses', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Pause Between Arabic & Translation: ${settings.pauseBetweenArabicAndTranslationSeconds}s',
              style: theme.textTheme.bodyMedium),
          Slider(
            value: settings.pauseBetweenArabicAndTranslationSeconds.toDouble(),
            min: 0,
            max: 10,
            divisions: 10,
            label: '${settings.pauseBetweenArabicAndTranslationSeconds}s',
            onChanged: (value) => notifier.setPauseBetweenArabicAndTranslation(value.round()),
          ),
          Text('Pause Between Ayahs: ${settings.pauseBetweenAyahsSeconds}s', style: theme.textTheme.bodyMedium),
          Slider(
            value: settings.pauseBetweenAyahsSeconds.toDouble(),
            min: 0,
            max: 10,
            divisions: 10,
            label: '${settings.pauseBetweenAyahsSeconds}s',
            onChanged: (value) => notifier.setPauseBetweenAyahs(value.round()),
          ),
          const SizedBox(height: 24),

          Text('Narrator Voice', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            'Male voice used to speak the translation for the language selected above.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          _NarratorVoicePicker(
            languageCode: translationByIdentifier(settings.translationEdition).ttsLanguageCode,
            selectedVoiceId: settings.preferredNarratorVoiceId,
            onSelected: (voiceId) => notifier.setPreferredNarratorVoiceId(voiceId),
          ),
          const SizedBox(height: 24),

          Text('Reflection', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(
            'Used by Reflection Mode after each Ayah\'s Arabic and translation play.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final duration in ReflectionDuration.values)
                ChoiceChip(
                  label: Text(duration.label),
                  selected: settings.reflectionDuration == duration,
                  onSelected: (_) => notifier.setReflectionDuration(duration),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Lists the male voices available on this device for [languageCode] (via
/// [_narratorVoicesProvider] + the [kFemaleVoiceNameHints] heuristic, since
/// `flutter_tts` doesn't reliably expose a gender field) and lets the user
/// pick one to persist as [ListeningSettings.preferredNarratorVoiceId].
class _NarratorVoicePicker extends ConsumerWidget {
  final String languageCode;
  final String? selectedVoiceId;
  final ValueChanged<String?> onSelected;

  const _NarratorVoicePicker({
    required this.languageCode,
    required this.selectedVoiceId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final voicesAsync = ref.watch(_narratorVoicesProvider(languageCode));
    final theme = Theme.of(context);

    return voicesAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (_, _) => Text('Could not load device voices.', style: theme.textTheme.bodySmall),
      data: (voices) {
        final maleVoices = voices.where((v) {
          final name = (v['name'] ?? '').toLowerCase();
          return !kFemaleVoiceNameHints.any((hint) => name.contains(hint));
        }).toList();
        final options = maleVoices.isNotEmpty ? maleVoices : voices;

        if (options.isEmpty) {
          return Text(
            'No device voices found for this language yet — the OS default will be used.',
            style: theme.textTheme.bodySmall,
          );
        }

        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Automatic'),
              selected: selectedVoiceId == null,
              onSelected: (_) => onSelected(null),
            ),
            for (final voice in options)
              ChoiceChip(
                label: Text(voice['name'] ?? 'Voice'),
                selected: selectedVoiceId == voice['name'],
                onSelected: (_) => onSelected(voice['name']),
              ),
          ],
        );
      },
    );
  }
}
