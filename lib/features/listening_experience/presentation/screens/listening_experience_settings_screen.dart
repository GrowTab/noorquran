import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../translations/presentation/providers/translation_providers.dart';
import '../../domain/entities/listening_mode.dart';
import '../../domain/entities/reflection_duration.dart';
import '../providers/listening_settings_providers.dart';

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
