import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/core_providers.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/onboarding_prefs.dart';

enum _OnboardingStep { welcome, loading, intro }

class _IntroSlide {
  const _IntroSlide({required this.icon, required this.title, required this.description});

  final IconData icon;
  final String title;
  final String description;
}

const _introSlides = [
  _IntroSlide(
    icon: Icons.menu_book_rounded,
    title: 'Complete Quran Reader',
    description:
        'Experience the Divine Word with elegant typography and seamless navigation designed for deep focus.',
  ),
  _IntroSlide(
    icon: Icons.headphones_rounded,
    title: 'Immersive Recitation',
    description: 'Listen to renowned reciters with synchronized verse highlighting and offline playback.',
  ),
  _IntroSlide(
    icon: Icons.auto_awesome_rounded,
    title: 'Track Your Journey',
    description: 'Bookmark verses, take notes, and follow your memorization progress every step of the way.',
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  _OnboardingStep _step = _OnboardingStep.welcome;
  final _introController = PageController();
  int _introIndex = 0;
  double _loadProgress = 0;

  void _startLoading() {
    setState(() => _step = _OnboardingStep.loading);
    _runLoadingAnimation();
  }

  Future<void> _runLoadingAnimation() async {
    for (var i = 0; i <= 100; i += 4) {
      await Future.delayed(const Duration(milliseconds: 40));
      if (!mounted) return;
      setState(() => _loadProgress = i / 100);
    }
    if (!mounted) return;
    setState(() => _step = _OnboardingStep.intro);
  }

  Future<void> _finish() async {
    final settingsBox = ref.read(settingsBoxProvider);
    await settingsBox.put(OnboardingPrefs.hasCompletedOnboardingKey, true);
    if (!mounted) return;
    GoRouter.of(context).go(AppRoutes.home);
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).brightness == Brightness.dark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: SafeArea(
        child: switch (_step) {
          _OnboardingStep.welcome => _WelcomeStep(onGetStarted: _startLoading, onContinueAsGuest: _finish),
          _OnboardingStep.loading => _LoadingStep(progress: _loadProgress),
          _OnboardingStep.intro => _IntroStep(
              controller: _introController,
              index: _introIndex,
              onIndexChanged: (i) => setState(() => _introIndex = i),
              onFinish: _finish,
            ),
        },
      ),
    );
  }
}

class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.onGetStarted, required this.onContinueAsGuest});

  final VoidCallback onGetStarted;
  final VoidCallback onContinueAsGuest;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.primaryDark, AppColors.primary],
              ),
            ),
            child: Center(
              child: Icon(Icons.mosque_rounded, size: 96, color: Colors.white.withValues(alpha: 0.85)),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            children: [
              Text('Begin Your Spiritual Journey', textAlign: TextAlign.center, style: textTheme.headlineMedium?.copyWith(color: AppColors.primary)),
              const SizedBox(height: 12),
              Text(
                'Experience a more meaningful connection with the Quran through our refined digital companion.',
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              const _DotsIndicator(count: 3, activeIndex: 0),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: onGetStarted,
                  child: const Text('Get Started', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    side: BorderSide.none,
                    backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
                  ),
                  onPressed: onContinueAsGuest,
                  child: Text('Continue as Guest', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoadingStep extends StatelessWidget {
  const _LoadingStep({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Noor Al-Quran', style: textTheme.headlineMedium?.copyWith(color: AppColors.primary)),
          const SizedBox(height: 8),
          Text('Divine Wisdom in Every Pixel', style: textTheme.bodyMedium),
          const SizedBox(height: 48),
          SizedBox(
            width: 220,
            height: 220,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 220,
                  height: 220,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 10,
                    backgroundColor: AppColors.accentGold.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${(progress * 100).round()}%', style: textTheme.displaySmall?.copyWith(color: AppColors.primary)),
                    Text('DOWNLOADED', style: textTheme.labelMedium),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 48),
          Text('Preparing your experience...', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          Text('All systems ready. Opening your spiritual journey...', textAlign: TextAlign.center, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _IntroStep extends StatelessWidget {
  const _IntroStep({
    required this.controller,
    required this.index,
    required this.onIndexChanged,
    required this.onFinish,
  });

  final PageController controller;
  final int index;
  final ValueChanged<int> onIndexChanged;
  final VoidCallback onFinish;

  bool get _isLast => index == _introSlides.length - 1;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Column(
            children: [
              Text('Noor Al-Quran', style: textTheme.headlineMedium?.copyWith(color: AppColors.primary)),
              Text('ENLIGHTEN YOUR SOUL', style: textTheme.labelMedium?.copyWith(letterSpacing: 2)),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: controller,
            itemCount: _introSlides.length,
            onPageChanged: onIndexChanged,
            itemBuilder: (context, i) {
              final slide = _introSlides[i];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: double.infinity,
                      height: 220,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.primary.withValues(alpha: 0.12), AppColors.accentGold.withValues(alpha: 0.12)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Center(
                        child: Container(
                          width: 88,
                          height: 88,
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                          child: Icon(slide.icon, size: 40, color: AppColors.primary),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(slide.title, style: textTheme.headlineSmall?.copyWith(color: AppColors.primary), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    Text(slide.description, style: textTheme.bodyLarge, textAlign: TextAlign.center),
                  ],
                ),
              );
            },
          ),
        ),
        _DotsIndicator(count: _introSlides.length, activeIndex: index),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () {
                    if (_isLast) {
                      onFinish();
                    } else {
                      controller.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                    }
                  },
                  child: Text(_isLast ? 'Get Started' : 'Next  →', style: const TextStyle(fontWeight: FontWeight.w600)),
                ),
              ),
              if (!_isLast) ...[
                const SizedBox(height: 12),
                TextButton(
                  onPressed: onFinish,
                  child: Text('SKIP INTRODUCTION', style: textTheme.labelMedium),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DotsIndicator extends StatelessWidget {
  const _DotsIndicator({required this.count, required this.activeIndex});

  final int count;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(count, (i) {
        final active = i == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 24 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: active ? AppColors.primary : AppColors.primary.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}
