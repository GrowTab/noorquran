import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../audio/presentation/providers/reciter_providers.dart';
import '../../../translations/presentation/widgets/translation_picker.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../providers/settings_providers.dart';
import '../widgets/profile_avatar_picker.dart';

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

    final sections = <Widget>[
      const _SettingsSection(
        title: 'Profile',
        icon: Icons.person_outline_rounded,
        child: _ProfileSection(),
      ),
      _SettingsSection(
        title: 'Appearance',
        icon: Icons.palette_outlined,
        child: SegmentedButton<AppThemeMode>(
          segments: const [
            ButtonSegment(value: AppThemeMode.light, label: Text('Light'), icon: Icon(Icons.light_mode_outlined)),
            ButtonSegment(value: AppThemeMode.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_outlined)),
            ButtonSegment(value: AppThemeMode.system, label: Text('System'), icon: Icon(Icons.brightness_auto_outlined)),
          ],
          selected: {settings.themeMode},
          onSelectionChanged: (selection) => notifier.setThemeMode(selection.first),
        ),
      ),
      _SettingsSection(
        title: 'Reading',
        icon: Icons.menu_book_outlined,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SettingsRow(
              icon: Icons.font_download_outlined,
              title: 'Arabic Font',
              subtitle: 'Uthmanic Hafs (default Mushaf script)',
              trailing: const Icon(Icons.check_circle, color: Colors.green),
            ),
            SizedBox(height: AppSpacing.md),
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
            SizedBox(height: AppSpacing.xs),
            _SettingsSwitchRow(
              icon: Icons.translate_outlined,
              title: 'Show Translation',
              value: settings.showTranslation,
              onChanged: notifier.setShowTranslation,
            ),
            _SettingsSwitchRow(
              icon: Icons.pin_outlined,
              title: 'Show Verse Numbers',
              value: settings.showVerseNumbers,
              onChanged: notifier.setShowVerseNumbers,
            ),
            _SettingsSwitchRow(
              icon: Icons.spellcheck_outlined,
              title: 'Show Word Meanings',
              subtitle: 'Word-by-word translation isn\'t available from the current data source yet',
              value: settings.showWordMeanings,
              onChanged: null,
            ),
          ],
        ),
      ),
      _SettingsSection(
        title: 'Translation',
        icon: Icons.language_outlined,
        child: TranslationPicker(
          selectedIdentifier: settings.translationEdition,
          onChanged: notifier.setTranslationEdition,
        ),
      ),
      _SettingsSection(
        title: 'Audio Reciter',
        icon: Icons.record_voice_over_outlined,
        child: DropdownButtonFormField<String>(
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
      ),
      _SettingsSection(
        title: 'Listening Experience',
        icon: Icons.headphones_outlined,
        child: _SettingsRow(
          icon: Icons.headphones_outlined,
          title: 'Listening Modes & Reflection',
          subtitle: 'Quran/Translation sequencing, pauses, reflection duration',
          trailing: const Icon(Icons.chevron_right),
          onTap: context.pushListeningExperienceSettings,
        ),
      ),
      _SettingsSection(
        title: 'Downloads',
        icon: Icons.download_for_offline_outlined,
        child: _SettingsRow(
          icon: Icons.download_for_offline_outlined,
          title: 'Recommended Resources',
          subtitle: 'Download the Quran for faster, fully offline use',
          trailing: const Icon(Icons.chevron_right),
          onTap: context.pushDownloads,
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView.separated(
        padding: EdgeInsets.all(AppSpacing.lg),
        itemCount: sections.length,
        separatorBuilder: (context, index) => SizedBox(height: AppSpacing.xl),
        itemBuilder: (context, index) {
          return sections[index]
              .animate()
              .fadeIn(duration: 250.ms, delay: (30 * index).ms)
              .slideY(begin: 0.05, end: 0);
        },
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.icon, required this.child});

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PremiumCard(
      padding: EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              SizedBox(width: AppSpacing.sm),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdRadius,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                borderRadius: AppRadius.smRadius,
              ),
              child: Icon(icon, size: 20, color: theme.colorScheme.primary),
            ),
            SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  if (subtitle != null) ...[
                    SizedBox(height: AppSpacing.xs / 2),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              SizedBox(width: AppSpacing.sm),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileSection extends ConsumerStatefulWidget {
  const _ProfileSection();

  @override
  ConsumerState<_ProfileSection> createState() => _ProfileSectionState();
}

class _ProfileSectionState extends ConsumerState<_ProfileSection> {
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: ref.read(settingsNotifierProvider).userName);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsNotifierProvider);
    if (_nameController.text != settings.userName && !_nameController.selection.isValid) {
      _nameController.text = settings.userName;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(32),
          onTap: () => showProfilePicturePicker(context, ref),
          child: Stack(
            children: [
              ProfileAvatar(imagePath: settings.profileImagePath, size: 64),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Theme.of(context).colorScheme.surface, width: 2),
                  ),
                  child: const Icon(Icons.edit_rounded, size: 12, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSpacing.md),
        Expanded(
          child: TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Your Name', border: OutlineInputBorder(), isDense: true),
            onSubmitted: (value) => ref.read(settingsNotifierProvider.notifier).setUserName(value),
            onTapOutside: (_) => ref.read(settingsNotifierProvider.notifier).setUserName(_nameController.text),
          ),
        ),
      ],
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return _SettingsRow(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
      ),
    );
  }
}
