import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../downloads/domain/entities/download_status.dart';
import '../../../downloads/presentation/providers/downloads_providers.dart';
import 'rotating_info_banner.dart';

/// The premium, animated experience shown while the complete Quran is
/// downloading automatically after "Get Started". Purely reactive to
/// [downloadsNotifierProvider] — the download itself runs independently of
/// this widget's lifecycle.
class PremiumDownloadExperience extends ConsumerStatefulWidget {
  const PremiumDownloadExperience({super.key, required this.onComplete});

  /// Invoked when the user taps "Enter Heart of Quran" on the ready screen.
  final VoidCallback onComplete;

  @override
  ConsumerState<PremiumDownloadExperience> createState() =>
      _PremiumDownloadExperienceState();
}

class _ByteSample {
  const _ByteSample(this.time, this.bytes);
  final DateTime time;
  final int bytes;
}

class _PremiumDownloadExperienceState
    extends ConsumerState<PremiumDownloadExperience> {
  final List<_ByteSample> _samples = [];

  void _recordSample(DownloadStatus status) {
    final now = DateTime.now();
    _samples.add(_ByteSample(now, status.downloadedBytes));
    if (_samples.length > 8) _samples.removeAt(0);
  }

  Duration? _estimatedRemaining(DownloadStatus status) {
    if (_samples.length < 2 || status.totalBytes <= 0) return null;
    final first = _samples.first;
    final last = _samples.last;
    final elapsed = last.time.difference(first.time).inMilliseconds;
    final bytesDelta = last.bytes - first.bytes;
    if (elapsed <= 0 || bytesDelta <= 0) return null;

    final bytesPerMs = bytesDelta / elapsed;
    final remainingBytes = status.remainingBytes;
    if (bytesPerMs <= 0) return null;

    return Duration(milliseconds: (remainingBytes / bytesPerMs).round());
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(downloadsNotifierProvider);
    _recordSample(status);
    final eta = _estimatedRemaining(status);

    // RepaintBoundary isolates this frequently-updating subtree's
    // compositing layers from the AnimatedSwitcher cross-fade below,
    // avoiding shared-layer render tree corruption during teardown.
    final content = RepaintBoundary(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: status.isComplete
            ? _QuranReadyCard(
                key: const ValueKey('success'),
                onEnter: widget.onComplete,
              )
            : _DownloadingContent(
                key: const ValueKey('downloading'),
                status: status,
                eta: eta,
              ),
      ),
    );

    if (status.isComplete) {
      return Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/background.png',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xxl,
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ],
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Image.asset('assets/images/background.png', fit: BoxFit.cover),
        ),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xxl,
                  vertical: AppSpacing.xxxl,
                ),
                child: content,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DownloadingContent extends StatelessWidget {
  const _DownloadingContent({
    super.key,
    required this.status,
    required this.eta,
  });

  final DownloadStatus status;
  final Duration? eta;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.primary.withValues(alpha: 0.08),
                border: Border.all(
                  color: AppColors.accentGold.withValues(alpha: 0.6),
                  width: 1.5,
                ),
              ),
              child: const Icon(
                Icons.auto_stories_rounded,
                color: AppColors.primary,
                size: 40,
              ),
            )
            .animate()
            .fadeIn(duration: 400.ms)
            .scale(begin: const Offset(0.85, 0.85)),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Noor Al-Quran',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'DIVINE WISDOM IN EVERY PIXEL',
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondaryLight,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: AppSpacing.xxxl),
        const RotatingInfoBanner(),
        const SizedBox(height: AppSpacing.xxl),
        if (status.isWaitingForNetwork)
          const _WaitingForNetworkCard(key: ValueKey('waiting'))
        else
          _ProgressCard(
            key: const ValueKey('progress'),
            status: status,
            eta: eta,
          ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({super.key, required this.status, required this.eta});

  final DownloadStatus status;
  final Duration? eta;

  static String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 MB';
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(mb >= 100 ? 0 : 1)} MB';
  }

  static String _formatDuration(Duration? duration) {
    if (duration == null) return 'Calculating…';
    if (duration.inSeconds <= 0) return 'Almost done';
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes <= 0) return '${seconds}s';
    return '${minutes}m ${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    final progress = status.progress.clamp(0, 1).toDouble();
    final percent = (progress * 100).round();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: AppRadius.xlRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDark.withValues(alpha: 0.92),
            const Color(0xFF06231C),
          ],
        ),
        border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Downloading Quran…',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.accentGold,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _ShimmerProgressBar(progress: progress),
          const SizedBox(height: AppSpacing.xl),
          Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.lg,
            children: [
              _Stat(
                icon: Icons.download_rounded,
                label: 'Downloaded',
                value:
                    '${_formatBytes(status.downloadedBytes)} / ${_formatBytes(status.totalBytes)}',
              ),
              _Stat(
                icon: Icons.hourglass_bottom_rounded,
                label: 'Remaining',
                value: _formatBytes(status.remainingBytes),
              ),
              _Stat(
                icon: Icons.schedule_rounded,
                label: 'Estimated Time',
                value: _formatDuration(eta),
              ),
            ],
          ),
          if (status.currentSurahName != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: AppRadius.smRadius,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(
                        AppColors.accentGold.withValues(alpha: 0.9),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'Surah ${status.currentSurahName}…',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    ).animate().fadeIn(duration: 300.ms).slideY(begin: 0.05, end: 0);
  }
}

/// A pill-shaped progress bar with a smoothly-animated gold→emerald fill and
/// a shimmering highlight sweep. Owns its own [AnimationController] with a
/// guaranteed [dispose] — deliberately avoids `flutter_animate`'s `repeat()`
/// helper here, since an infinitely-repeating ticker left attached to a
/// subtree that gets torn down abruptly (e.g. by a route change) can fire
/// against an already-disposed render object on a later frame.
class _ShimmerProgressBar extends StatefulWidget {
  const _ShimmerProgressBar({required this.progress});

  final double progress;

  @override
  State<_ShimmerProgressBar> createState() => _ShimmerProgressBarState();
}

class _ShimmerProgressBarState extends State<_ShimmerProgressBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.stop();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: Container(
        height: 14,
        color: Colors.white.withValues(alpha: 0.1),
        child: Stack(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: widget.progress, end: widget.progress),
              duration: const Duration(milliseconds: 400),
              builder: (context, value, _) => FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: value <= 0 ? 0.02 : value,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.accentGold, AppColors.primaryLight],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentGold.withValues(alpha: 0.6),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return FractionalTranslation(
                    translation: Offset(-1.6 + _controller.value * 3.2, 0),
                    child: FractionallySizedBox(
                      widthFactor: 0.25,
                      heightFactor: 1,
                      alignment: Alignment.centerLeft,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.white.withValues(alpha: 0),
                              Colors.white.withValues(alpha: 0.45),
                              Colors.white.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.accentGold.withValues(alpha: 0.16),
          ),
          child: Icon(icon, size: 15, color: AppColors.accentGold),
        ),
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label.toUpperCase(),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Colors.white.withValues(alpha: 0.6),
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A gently pulsing icon built on an implicit [AnimatedOpacity] driven by a
/// self-cancelling [Timer] rather than an infinitely-repeating explicit
/// controller, for the same teardown-safety reason as [_ShimmerProgressBar].
class _PulsingIcon extends StatefulWidget {
  const _PulsingIcon({required this.icon});

  final IconData icon;

  @override
  State<_PulsingIcon> createState() => _PulsingIconState();
}

class _PulsingIconState extends State<_PulsingIcon> {
  bool _dim = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (!mounted) return;
      setState(() => _dim = !_dim);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _dim ? 0.4 : 1,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOut,
      child: Icon(
        widget.icon,
        color: Colors.white.withValues(alpha: 0.9),
        size: 36,
      ),
    );
  }
}

class _WaitingForNetworkCard extends StatelessWidget {
  const _WaitingForNetworkCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: AppRadius.xlRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDark.withValues(alpha: 0.92),
            const Color(0xFF06231C),
          ],
        ),
        border: Border.all(color: AppColors.accentGold.withValues(alpha: 0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          const _PulsingIcon(icon: Icons.wifi_off_rounded),
          const SizedBox(height: AppSpacing.md),
          Text(
            'No internet connection.',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Waiting to continue download…',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 300.ms);
  }
}

class _QuranReadyCard extends StatelessWidget {
  const _QuranReadyCard({super.key, required this.onEnter});

  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      key: const ValueKey('success-column'),
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xxxl,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.92),
            borderRadius: AppRadius.xlRadius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primary.withValues(alpha: 0.1),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppColors.primary,
                      size: 40,
                    ),
                  )
                  .animate()
                  .scale(duration: 500.ms, curve: Curves.elasticOut)
                  .fadeIn(duration: 300.ms),
              const SizedBox(height: AppSpacing.xl),
              Text(
                    'Quran Ready',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.textPrimaryLight,
                      fontWeight: FontWeight.w800,
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 400.ms)
                  .slideY(begin: 0.1, end: 0),
              const SizedBox(height: AppSpacing.sm),
              Text(
                    'Your spiritual journey is ready to begin.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 350.ms, duration: 400.ms)
                  .slideY(begin: 0.1, end: 0),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.xlRadius,
                        ),
                      ),
                      onPressed: onEnter,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Enter Heart of Quran',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(width: AppSpacing.sm),
                          Icon(Icons.arrow_forward_rounded, size: 18),
                        ],
                      ),
                    ),
                  )
                  .animate()
                  .fadeIn(delay: 450.ms, duration: 400.ms)
                  .slideY(begin: 0.1, end: 0),
            ],
          ),
        ),
      ],
    );
  }
}
