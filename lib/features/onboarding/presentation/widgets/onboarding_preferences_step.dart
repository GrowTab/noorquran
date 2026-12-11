import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/di/core_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../settings/domain/entities/app_theme_mode.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/onboarding_prefs.dart';
import 'onboarding_background.dart';
import 'onboarding_progress_dots.dart';
import 'onboarding_top_bar.dart';

/// Screen 2 — "Your Quran, Your Journey": notification/reminder/theme
/// preferences plus a language row, all persisted before the download
/// kicks off.
class OnboardingPreferencesStep extends ConsumerStatefulWidget {
  const OnboardingPreferencesStep({super.key, required this.onContinue});

  final VoidCallback onContinue;

  @override
  ConsumerState<OnboardingPreferencesStep> createState() =>
      _OnboardingPreferencesStepState();
}

class _OnboardingPreferencesStepState
    extends ConsumerState<OnboardingPreferencesStep> {
  bool _notificationsEnabled = false;
  bool _dailyReminderEnabled = false;

  Future<void> _toggleNotifications() async {
    final next = !_notificationsEnabled;
    if (next) {
      final status = await Permission.notification.request();
      if (!status.isGranted && !status.isLimited) return;
    }
    if (!mounted) return;
    setState(() => _notificationsEnabled = next);
  }

  Future<void> _continue() async {
    final settingsBox = ref.read(settingsBoxProvider);
    await settingsBox.put(
      OnboardingPrefs.notificationsEnabledKey,
      _notificationsEnabled,
    );
    await settingsBox.put(
      OnboardingPrefs.dailyReminderEnabledKey,
      _dailyReminderEnabled,
    );
    widget.onContinue();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark =
        ref.watch(settingsNotifierProvider).themeMode == AppThemeMode.dark;

    return OnboardingBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xxl,
            AppSpacing.lg,
            AppSpacing.xxl,
            AppSpacing.xxl,
          ),
          child: Column(
            children: [
              const OnboardingTopBar(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.xl),
                      ClipRRect(
                        borderRadius: AppRadius.xlRadius,
                        child: Image.asset(
                          'assets/images/onboarding_image_1.png',
                          width: 220,
                          height: 220,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      Text(
                        'Your Quran, Your Journey',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Tailor your experience to find peace and focus in every verse.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      _PreferenceOptionTile(
                        icon: Icons.notifications_none_rounded,
                        label: 'Enable Notifications',
                        selected: _notificationsEnabled,
                        onTap: _toggleNotifications,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _PreferenceOptionTile(
                        icon: Icons.event_repeat_rounded,
                        label: 'Daily Reminder',
                        selected: _dailyReminderEnabled,
                        onTap: () => setState(
                          () => _dailyReminderEnabled = !_dailyReminderEnabled,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _PreferenceOptionTile(
                        icon: Icons.dark_mode_outlined,
                        label: 'Dark Mode',
                        selected: isDark,
                        onTap: () => ref
                            .read(settingsNotifierProvider.notifier)
                            .setThemeMode(
                              isDark ? AppThemeMode.light : AppThemeMode.dark,
                            ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      const _LanguageOptionTile(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppRadius.xlRadius,
                    ),
                  ),
                  onPressed: _continue,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Continue',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(width: AppSpacing.sm),
                      Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PreferenceOptionTile extends StatelessWidget {
  const _PreferenceOptionTile({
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
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: AppRadius.xlRadius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.08)
                : AppColors.surfaceLight,
            borderRadius: AppRadius.xlRadius,
            border: Border.all(
              color: selected
                  ? AppColors.primary
                  : Colors.black.withValues(alpha: 0.06),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected
                    ? AppColors.primary
                    : AppColors.textSecondaryLight,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  label,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.textPrimaryLight,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// English is currently the only supported language, so this row is always
/// in its "selected" state — the dots mirror the design's mini language
/// carousel without implying other languages are swipe-able yet.
class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: AppRadius.xlRadius,
        border: Border.all(color: AppColors.primary, width: 1.5),
        boxShadow: AppShadows.subtle(),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.language_rounded,
            color: AppColors.primary,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              'English (Default)',
              style: textTheme.bodyLarge?.copyWith(
                color: AppColors.textPrimaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const OnboardingProgressDots(
            count: 3,
            activeIndex: 2,
            activeColor: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.md),
          const Icon(
            Icons.check_circle_rounded,
            color: AppColors.primary,
            size: 20,
          ),
        ],
      ),
    );
  }
}
