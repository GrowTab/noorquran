import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../audio/presentation/providers/reciter_providers.dart';
import '../../../translations/presentation/widgets/translation_picker.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../providers/settings_providers.dart';

/// The Settings tab: theme, Arabic font/size/line-height, translation
/// edition, audio reciter, and reading toggles — all persisted via
/// [settingsNotifierProvider].
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider);
    final notifier = ref.read(settingsNotifierProvider.notifier);
    final reciters = ref.watch(recitersProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Appearance', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          SegmentedButton<AppThemeMode>(
            segments: const [
              ButtonSegment(value: AppThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
              ButtonSegment(value: AppThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
              ButtonSegment(value: AppThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto_outlined)),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (selection) => notifier.setThemeMode(selection.first),
          ),
          const SizedBox(height: 24),

          Text('Reading', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Arabic Font'),
            subtitle: const Text('Uthmanic Hafs (default Mushaf script)'),
            trailing: const Icon(Icons.check_circle, color: Colors.green),
          ),
          const SizedBox(height: 8),
          Text('Arabic Font Size: ${settings.arabicFontSize.round()}', style: theme.textTheme.bodyMedium),
          Slider(
            value: settings.arabicFontSize,
            min: 16,
            max: 40,
            divisions: 12,
            label: settings.arabicFontSize.round().toString(),
            onChanged: (value) => notifier.setArabicFontSize(value),
          ),
          Text('Line Height: ${settings.lineHeight.toStringAsFixed(1)}', style: theme.textTheme.bodyMedium),
          Slider(
            value: settings.lineHeight,
            min: 1.2,
            max: 2.6,
            divisions: 14,
            label: settings.lineHeight.toStringAsFixed(1),
            onChanged: (value) => notifier.setLineHeight(value),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show Translation'),
            value: settings.showTranslation,
            onChanged: notifier.setShowTranslation,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show Verse Numbers'),
            value: settings.showVerseNumbers,
            onChanged: notifier.setShowVerseNumbers,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Show Word Meanings'),
            subtitle: const Text('Word-by-word translation isn\'t available from the current data source yet'),
            value: settings.showWordMeanings,
            onChanged: null,
          ),
          const SizedBox(height: 24),

          Text('Translation', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          TranslationPicker(
            selectedIdentifier: settings.translationEdition,
            onChanged: notifier.setTranslationEdition,
          ),
          const SizedBox(height: 24),

          Text('Audio Reciter', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: settings.reciterEdition,
            decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
            items: [
              for (final reciter in reciters)
                DropdownMenuItem(value: reciter.edition, child: Text(reciter.name)),
            ],
            onChanged: (value) {
              if (value != null) notifier.setReciterEdition(value);
            },
          ),
          const SizedBox(height: 24),

          Text('Listening Experience', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.headphones_outlined),
            title: const Text('Listening Modes & Reflection'),
            subtitle: const Text('Quran/Translation sequencing, pauses, reflection duration'),
            trailing: const Icon(Icons.chevron_right),
            onTap: context.pushListeningExperienceSettings,
          ),
          const SizedBox(height: 24),

          Text('Downloads', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.download_for_offline_outlined),
            title: const Text('Recommended Resources'),
            subtitle: const Text('Download the Quran for faster, fully offline use'),
            trailing: const Icon(Icons.chevron_right),
            onTap: context.pushDownloads,
          ),
        ],
      ),
    );
  }
}
