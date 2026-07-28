import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../audio/presentation/providers/audio_player_state.dart';
import '../../../audio/presentation/screens/now_playing_screen.dart';
import '../../../home/domain/entities/last_read.dart';
import '../../../home/presentation/providers/home_providers.dart';

class QuickAccessCards extends ConsumerWidget {
  const QuickAccessCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(audioPlayerControllerProvider);
    final lastRead = ref.watch(lastReadNotifierProvider).valueOrNull;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: _ContinueListeningCard(audioState: audioState)),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: _LastReadCard(lastRead: lastRead)),
        ],
      ),
    );
  }
}

class _ContinueListeningCard extends StatelessWidget {
  final AudioPlayerState audioState;

  const _ContinueListeningCard({required this.audioState});

  @override
  Widget build(BuildContext context) {
    final track = audioState.currentTrack;
    final progress = audioState.duration != null && audioState.duration!.inMilliseconds > 0
        ? (audioState.position.inMilliseconds / audioState.duration!.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return Material(
      color: Colors.transparent,
      borderRadius: AppRadius.lgRadius,
      child: InkWell(
        borderRadius: AppRadius.lgRadius,
        onTap: track == null
            ? () => context.goQuran()
            : () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NowPlayingScreen())),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primaryDark, AppColors.primary],
            ),
            borderRadius: AppRadius.lgRadius,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Icon(Icons.headphones_rounded, color: Colors.white),
                  if (track != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${(progress * 100).round()}% DONE',
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                track == null ? 'Nothing Playing' : 'Continue Listening',
                style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 2),
              Text(
                track == null ? 'Start Listening' : track.surahNameEnglish,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
              ),
              if (track != null) ...[
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    valueColor: const AlwaysStoppedAnimation(AppColors.accentGold),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _LastReadCard extends StatelessWidget {
  final LastRead? lastRead;

  const _LastReadCard({required this.lastRead});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: AppRadius.lgRadius,
      child: InkWell(
        borderRadius: AppRadius.lgRadius,
        onTap: lastRead == null ? () => context.goQuran() : () => context.pushSurah(lastRead!.surahNumber),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: AppRadius.lgRadius,
            border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: isDark ? 0.12 : 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.menu_book_rounded, color: AppColors.accentGold),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Last Viewed',
                style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
              ),
              const SizedBox(height: 2),
              Text(
                lastRead == null ? 'Start Reading' : lastRead!.surahNameEnglish,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              if (lastRead != null) ...[
                const SizedBox(height: 2),
                Text(
                  'Ayah ${lastRead!.ayahNumber}',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
