import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/audio_player_controller.dart';
import '../screens/now_playing_screen.dart';
import 'cast_button.dart';

/// Persistent playback bar shown above the bottom navigation whenever a
/// queue is loaded, per the spec's "Mini Player" requirement. Tapping it
/// opens the full Now Playing screen.
class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(audioPlayerControllerProvider);
    final controller = ref.read(audioPlayerControllerProvider.notifier);
    final track = playerState.currentTrack;

    if (track == null) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final progress = playerState.duration == null || playerState.duration == Duration.zero
        ? 0.0
        : playerState.position.inMilliseconds / playerState.duration!.inMilliseconds;

    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      child: InkWell(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const NowPlayingScreen()),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 2,
              backgroundColor: Colors.transparent,
              color: AppColors.accentGold,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Text('${track.ayahNumberInSurah}', style: theme.textTheme.bodyMedium),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(track.surahNameEnglish, style: theme.textTheme.titleMedium, overflow: TextOverflow.ellipsis),
                        Text(
                          'Ayah ${track.ayahNumberInSurah}',
                          style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12, color: theme.colorScheme.outline),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: controller.seekToPrevious,
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                  IconButton(
                    onPressed: controller.togglePlayPause,
                    icon: Icon(playerState.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill, size: 34),
                  ),
                  IconButton(
                    onPressed: controller.seekToNext,
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
                  const CastButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
