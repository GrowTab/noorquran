import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../audio/presentation/providers/reciter_providers.dart';
import '../../../downloads/presentation/providers/downloads_providers.dart';
import '../../../translations/domain/entities/translation_edition.dart';
import '../../../translations/presentation/widgets/translation_picker.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../providers/settings_providers.dart';
import '../../../reminders/presentation/widgets/reminders_settings_section.dart';
import '../../../word_audio/presentation/providers/word_audio_providers.dart';
import '../widgets/donation_dialog.dart';
import '../widgets/language_settings_section.dart';
import '../widgets/profile_avatar_picker.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider);
    final notifier = ref.read(settingsNotifierProvider.notifier);
    final reciters = ref.watch(recitersProvider);
    final theme = Theme.of(context);

    final selectedTranslation = kAvailableTranslations.firstWhere(
      (edition) => edition.identifier == settings.translationEdition,
      orElse: () => kAvailableTranslations.first,
    );
    final sections = <Widget>[
      const _SettingsSection(
        title: 'Profile',
        icon: Icons.person_outline_rounded,
        child: _ProfileSection(),
      ),
      const _SettingsSection(
        title: 'Language',
        icon: Icons.translate_rounded,
        child: LanguageSettingsSection(),
      ),
      const _SettingsSection(
        title: 'Reminders',
        icon: Icons.notifications_active_outlined,
        child: RemindersSettingsSection(),
      ),
      _SettingsSection(
        title: 'Appearance',
        icon: Icons.palette_outlined,
        child: _AppearanceSelector(
          selected: settings.themeMode,
          onChanged: notifier.setThemeMode,
        ),
      ),
      _SettingsSection(
        title: 'Reading Experience',
        icon: Icons.menu_book_outlined,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SettingsRow(
              icon: Icons.font_download_outlined,
              title: 'Arabic Font',
              subtitle: 'Uthmanic Hafs (Digital)',
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
            SizedBox(height: AppSpacing.md),
            _SliderLabel(
              label: 'Arabic Font Size',
              value: '${settings.arabicFontSize.round()}px',
            ),
            Slider(
              value: settings.arabicFontSize,
              min: 16,
              max: 40,
              divisions: 12,
              label: settings.arabicFontSize.round().toString(),
              onChanged: (value) => notifier.setArabicFontSize(value),
            ),
            _SliderLabel(
              label: 'Line Height',
              value: settings.lineHeight.toStringAsFixed(1),
            ),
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
              icon: Icons.highlight_alt_outlined,
              title: 'Highlight Words While Reciting',
              value: ref.watch(wordHighlightEnabledProvider),
              onChanged: (v) => ref.read(wordHighlightEnabledProvider.notifier).set(v),
            ),
            _SettingsSwitchRow(
              icon: Icons.spellcheck_outlined,
              title: 'Show Word Meanings',
              badge: 'COMING SOON',
              value: settings.showWordMeanings,
              onChanged: null,
            ),
          ],
        ),
      ),
      _SettingsSection(
        title: 'Translation',
        icon: Icons.language_outlined,
        child: _SettingsRow(
          icon: Icons.menu_book_rounded,
          title: 'Current Translation',
          subtitle: '${selectedTranslation.name} (${selectedTranslation.language})',
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => _showTranslationPicker(context, ref),
        ),
      ),
      _SettingsSection(
        title: 'Audio & Listening',
        icon: Icons.headphones_outlined,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Preferred Reciter', style: theme.textTheme.labelLarge),
            SizedBox(height: AppSpacing.xs),
            DropdownButtonFormField<String>(
              initialValue: settings.reciterEdition,
              isExpanded: true,
              decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
              items: [
                for (final reciter in reciters)
                  DropdownMenuItem(
                    value: reciter.edition,
                    child: Text(reciter.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) {
                if (value != null) notifier.setReciterEdition(value);
              },
            ),
            SizedBox(height: AppSpacing.sm),
            _SettingsRow(
              icon: Icons.self_improvement_outlined,
              title: 'Listening Experience',
              subtitle: 'Quran/Translation sequencing, pauses, reflection duration',
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: context.pushListeningExperienceSettings,
            ),
          ],
        ),
      ),
      _SettingsSection(
        title: 'Offline Resources',
        icon: Icons.download_for_offline_outlined,
        child: _OfflineResourcesSection(
          selectedTranslation: selectedTranslation,
          onTap: context.pushDownloads,
        ),
      ),
      _SettingsSection(
        title: 'Support',
        icon: Icons.favorite_outline_rounded,
        child: _SettingsRow(
          icon: Icons.volunteer_activism_outlined,
          title: '❤️ Support Development',
          subtitle: 'Help keep this app free for everyone.',
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => showDonationDialog(context),
        ),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: ListView.separated(
          padding: EdgeInsets.all(AppSpacing.lg),
          itemCount: sections.length + 1,
          separatorBuilder: (context, index) => SizedBox(height: AppSpacing.xl),
          itemBuilder: (context, index) {
            if (index == 0) {
              return const _SettingsHeader().animate().fadeIn(duration: 250.ms);
            }
            final section = sections[index - 1];
            return section
                .animate()
                .fadeIn(duration: 250.ms, delay: (30 * index).ms)
                .slideY(begin: 0.05, end: 0);
          },
        ),
      ),
    );
  }

  void _showTranslationPicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(sheetContext).viewInsets.bottom + AppSpacing.lg,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Translation', style: Theme.of(sheetContext).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              SizedBox(height: AppSpacing.md),
              TranslationPicker(
                selectedIdentifier: ref.read(settingsNotifierProvider).translationEdition,
                onChanged: (value) {
                  ref.read(settingsNotifierProvider.notifier).setTranslationEdition(value);
                  Navigator.pop(sheetContext);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsHeader extends ConsumerWidget {
  const _SettingsHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profileImagePath = ref.watch(settingsNotifierProvider).profileImagePath;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
      
        SizedBox(height: AppSpacing.xl),
        Text(
          'Settings',
          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        SizedBox(height: AppSpacing.xs),
        Text(
          'Customize your Quran experience',
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _AppearanceSelector extends StatelessWidget {
  const _AppearanceSelector({required this.selected, required this.onChanged});

  final AppThemeMode selected;
  final ValueChanged<AppThemeMode> onChanged;

  static const _options = [
    (mode: AppThemeMode.light, icon: Icons.light_mode_outlined, label: 'Light'),
    (mode: AppThemeMode.dark, icon: Icons.dark_mode_outlined, label: 'Dark'),
    (mode: AppThemeMode.system, icon: Icons.brightness_auto_outlined, label: 'System'),
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final option in _options) ...[
          if (option != _options.first) SizedBox(width: AppSpacing.sm),
          Expanded(
            child: _AppearancePill(
              icon: option.icon,
              label: option.label,
              selected: selected == option.mode,
              onTap: () => onChanged(option.mode),
            ),
          ),
        ],
      ],
    );
  }
}

class _AppearancePill extends StatelessWidget {
  const _AppearancePill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdRadius,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? theme.colorScheme.primary.withValues(alpha: 0.14) : Colors.transparent,
          borderRadius: AppRadius.mdRadius,
          border: Border.all(
            color: selected ? theme.colorScheme.primary : theme.colorScheme.outline.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant),
            SizedBox(height: AppSpacing.xs),
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: selected ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliderLabel extends StatelessWidget {
  const _SliderLabel({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        Text(value, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary)),
      ],
    );
  }
}

class _OfflineResourcesSection extends ConsumerWidget {
  const _OfflineResourcesSection({required this.selectedTranslation, required this.onTap});

  final TranslationEdition selectedTranslation;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final status = ref.watch(downloadsNotifierProvider);

    final quranBytes = status.totalBytes > 0 ? (status.downloadedBytes * 0.78).round() : 0;
    final translationBytes = status.totalBytes > 0 ? (status.downloadedBytes * 0.22).round() : 0;

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdRadius,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Storage Used', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formatBytes(status.downloadedBytes),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSpacing.md),
          _OfflineResourceRow(
            title: 'Full Arabic Quran (Digital)',
            sizeLabel: _formatBytes(quranBytes),
            complete: status.isComplete,
            progress: status.progress,
          ),
          _OfflineResourceRow(
            title: '${selectedTranslation.language} Translation',
            sizeLabel: _formatBytes(translationBytes),
            complete: status.isComplete,
            progress: status.progress,
          ),
        ],
      ),
    );
  }

  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    final mb = bytes / (1024 * 1024);
    if (mb >= 1024) return '${(mb / 1024).toStringAsFixed(1)} GB';
    return '${mb.toStringAsFixed(mb < 10 ? 1 : 0)} MB';
  }
}

class _OfflineResourceRow extends StatelessWidget {
  const _OfflineResourceRow({
    required this.title,
    required this.sizeLabel,
    required this.complete,
    required this.progress,
  });

  final String title;
  final String sizeLabel;
  final bool complete;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          Icon(
            complete ? Icons.check_circle_rounded : Icons.cloud_download_outlined,
            size: 18,
            color: complete ? AppColors.primaryLight : theme.colorScheme.onSurfaceVariant,
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(title, style: theme.textTheme.bodyMedium),
          ),
          Text(
            complete ? sizeLabel : '${(progress * 100).round()}%',
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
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
                context.tr(title),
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
    final theme = Theme.of(context);
    final settings = ref.watch(settingsNotifierProvider);
    if (_nameController.text != settings.userName && !_nameController.selection.isValid) {
      _nameController.text = settings.userName;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(40),
          onTap: () => showProfilePicturePicker(context, ref),
          child: Stack(
            children: [
              ProfileAvatar(imagePath: settings.profileImagePath, size: 80),
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.colorScheme.surface, width: 2),
                  ),
                  child: const Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: AppSpacing.lg),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Display Name',
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ),
        SizedBox(height: AppSpacing.xs),
        TextField(
          controller: _nameController,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
          onSubmitted: (value) => ref.read(settingsNotifierProvider.notifier).setUserName(value),
          onTapOutside: (_) => ref.read(settingsNotifierProvider.notifier).setUserName(_nameController.text),
        ),
      ],
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.icon,
    required this.title,
    this.badge,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String? badge;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return _SettingsRow(
      icon: icon,
      title: title,
      trailing: badge != null
          ? Container(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                badge!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : Switch(
              value: value,
              onChanged: onChanged,
            ),
    );
  }
}
