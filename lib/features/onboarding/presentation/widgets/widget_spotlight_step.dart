import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:home_widget/home_widget.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import 'onboarding_background.dart';
import 'onboarding_progress_dots.dart';
import 'onboarding_top_bar.dart';

/// Final onboarding step: a mock-up of the real home-screen widget plus a
/// button that fires the system's "add widget" prompt directly, so the user
/// doesn't have to know how to do that themselves (long-press home screen ->
/// widgets -> find the app) to discover the feature exists at all.
class WidgetSpotlightStep extends StatelessWidget {
  const WidgetSpotlightStep({super.key, required this.onFinish});

  final VoidCallback onFinish;

  Future<void> _requestPinWidget() async {
    final supported = await HomeWidget.isRequestPinWidgetSupported() ?? false;
    if (supported) {
      // Fire-and-forget: this hands off to a system/launcher confirmation
      // overlay outside our UI, so there's nothing further to await here —
      // move on to Home immediately rather than leaving the user stuck on
      // this step.
      await HomeWidget.requestPinWidget(androidName: 'PrayerWidgetProvider');
    }
    onFinish();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return OnboardingBackground(
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.lg, AppSpacing.xxl, AppSpacing.xxl),
          child: Column(
            children: [
              const OnboardingTopBar(),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.xxxl),
                      Text(
                        'Never Lose Your Place',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.playfairDisplay(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.primary),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Pin the home screen widget for prayer times at a glance and a one-tap way back to your last Ayah.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyLarge?.copyWith(color: AppColors.textSecondaryLight),
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                      const _WidgetMockup().animate().fadeIn(duration: 400.ms).slideY(begin: 0.08, end: 0),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              const OnboardingProgressDots(activeIndex: 3),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.xlRadius),
                  ),
                  onPressed: _requestPinWidget,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.widgets_rounded, size: 18),
                      SizedBox(width: AppSpacing.sm),
                      Text('Add Widget to Home Screen', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              TextButton(
                onPressed: onFinish,
                child: Text('Maybe Later', style: TextStyle(color: AppColors.textSecondaryLight, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Static preview matching the real widget's design (see
/// android/app/src/main/res/layout/prayer_widget_layout.xml): dark-green
/// gradient card, live clock row, current/next prayer, prayer strip, and the
/// continue-reading pill.
class _WidgetMockup extends StatelessWidget {
  const _WidgetMockup();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        borderRadius: AppRadius.xlRadius,
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: AppShadows.floating(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                '15:47',
                style: GoogleFonts.robotoMono(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
                child: const Text('Now: Dhuhr', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text('Next: Asr • 15:50', style: TextStyle(color: AppColors.accentGold, fontSize: 15, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _MockPrayerTime(label: 'Fajr', time: '03:43'),
              _MockPrayerTime(label: 'Dhuhr', time: '12:09'),
              _MockPrayerTime(label: 'Asr', time: '15:50'),
              _MockPrayerTime(label: 'Maghrib', time: '19:03'),
              _MockPrayerTime(label: 'Isha', time: '20:30'),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(10)),
            child: const Row(
              children: [
                Text('📖', style: TextStyle(fontSize: 13)),
                SizedBox(width: 6),
                Text(
                  'Continue: Al-Faatiha • Ayah 6',
                  style: TextStyle(color: AppColors.accentGold, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MockPrayerTime extends StatelessWidget {
  const _MockPrayerTime({required this.label, required this.time});

  final String label;
  final String time;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 10)),
        Text(time, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
