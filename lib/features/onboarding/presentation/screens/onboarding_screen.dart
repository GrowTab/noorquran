import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/core_providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../downloads/presentation/providers/downloads_providers.dart';
import '../../data/onboarding_prefs.dart';
import '../widgets/feature_showcase_step.dart';
import '../widgets/onboarding_preferences_step.dart';
import '../widgets/premium_download_experience.dart';
import '../widgets/widget_spotlight_step.dart';

enum _OnboardingStep { features, preferences, downloading, widgetSpotlight }

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _OnboardingStep _step = _OnboardingStep.features;

  void _goToPreferences() => setState(() => _step = _OnboardingStep.preferences);

  void _startDownload() {
    setState(() => _step = _OnboardingStep.downloading);
    // Fire-and-forget: the download runs against the shared provider
    // container and keeps going regardless of this widget's lifecycle.
    ref.read(downloadsNotifierProvider.notifier).ensureQuranDownloaded();
  }

  void _goToWidgetSpotlight() => setState(() => _step = _OnboardingStep.widgetSpotlight);

  Future<void> _finish() async {
    final settingsBox = ref.read(settingsBoxProvider);
    await settingsBox.put(OnboardingPrefs.hasCompletedOnboardingKey, true);
    if (!mounted) return;
    GoRouter.of(context).go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: switch (_step) {
        _OnboardingStep.features => FeatureShowcaseStep(onNext: _goToPreferences),
        _OnboardingStep.preferences => OnboardingPreferencesStep(onContinue: _startDownload),
        _OnboardingStep.downloading => PremiumDownloadExperience(onComplete: _goToWidgetSpotlight),
        _OnboardingStep.widgetSpotlight => WidgetSpotlightStep(onFinish: _finish),
      },
    );
  }
}
