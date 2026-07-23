import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/repeat_mode.dart';
import '../providers/audio_player_controller.dart';
import '../widgets/cast_button.dart';

/// Full-screen "Now Playing" experience: large Ayah context, seek bar,
/// playback speed, repeat toggle, and next/previous — per the Audio Player
/// requirements (Play/Pause/Stop, Next/Previous Ayah, Repeat Ayah/Surah,
/// Playback Speed, Seek).
class NowPlayingScreen extends ConsumerWidget {
  const NowPlayingScreen({super.key});

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playerState = ref.watch(audioPlayerControllerProvider);
    final controller = ref.read(audioPlayerControllerProvider.notifier);
    final track = playerState.currentTrack;
    final theme = Theme.of(context);

    if (track == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Nothing is playing right now.')),
      );
    }

    final duration = playerState.duration ?? Duration.zero;
    final position = playerState.position > duration ? duration : playerState.position;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Now Playing'),
        actions: [
          const CastButton(),
          PopupMenuButton<Duration?>(
            tooltip: 'Sleep timer',
            onSelected: controller.setSleepTimer,
            itemBuilder: (context) => [
              for (final minutes in const [5, 10, 15, 30, 45, 60])
                PopupMenuItem(value: Duration(minutes: minutes), child: Text('$minutes minutes')),
              if (playerState.hasSleepTimer) const PopupMenuItem(value: null, child: Text('Cancel timer')),
            ],
            icon: Icon(
              playerState.hasSleepTimer ? Icons.bedtime : Icons.bedtime_outlined,
              color: playerState.hasSleepTimer ? AppColors.accentGold : null,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          children: [
            const Spacer(),
            Text(track.surahNameArabic, style: AppTextStyles.arabicAyah(fontSize: 34, color: AppColors.accentGold)),
            const SizedBox(height: 8),
            Text(track.surahNameEnglish, style: theme.textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Ayah ${track.ayahNumberInSurah} of ${playerState.queue.length}',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
            ),
            if (playerState.isCasting) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cast_connected, size: 16, color: AppColors.accentGold),
                  const SizedBox(width: 6),
                  Text(
                    'Casting to ${playerState.castDeviceName ?? 'device'}',
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.accentGold),
                  ),
                ],
              ),
            ],
            const Spacer(),
            Slider(
              value: position.inMilliseconds.toDouble().clamp(0, duration.inMilliseconds.toDouble().clamp(1, double.infinity)),
              max: duration.inMilliseconds.toDouble().clamp(1, double.infinity),
              onChanged: (value) => controller.seek(Duration(milliseconds: value.toInt())),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatDuration(position), style: theme.textTheme.bodyMedium),
                Text(_formatDuration(duration), style: theme.textTheme.bodyMedium),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                IconButton(
                  tooltip: 'Repeat',
                  onPressed: () {
                    final next = switch (playerState.repeatMode) {
                      RepeatMode.none => RepeatMode.repeatAyah,
                      RepeatMode.repeatAyah => RepeatMode.repeatSurah,
                      RepeatMode.repeatSurah => RepeatMode.none,
                    };
                    controller.setRepeatMode(next);
                  },
                  icon: Icon(
                    switch (playerState.repeatMode) {
                      RepeatMode.none => Icons.repeat,
                      RepeatMode.repeatAyah => Icons.repeat_one,
                      RepeatMode.repeatSurah => Icons.repeat_on,
                    },
                    color: playerState.repeatMode == RepeatMode.none ? null : AppColors.accentGold,
                  ),
                ),
                IconButton(
                  iconSize: 36,
                  onPressed: controller.seekToPrevious,
                  icon: const Icon(Icons.skip_previous_rounded),
                ),
                IconButton(
                  iconSize: 64,
                  onPressed: controller.togglePlayPause,
                  icon: Icon(playerState.isPlaying ? Icons.pause_circle_filled : Icons.play_circle_fill),
                ),
                IconButton(
                  iconSize: 36,
                  onPressed: controller.seekToNext,
                  icon: const Icon(Icons.skip_next_rounded),
                ),
                PopupMenuButton<double>(
                  tooltip: 'Playback speed',
                  onSelected: controller.setSpeed,
                  itemBuilder: (context) => const [0.5, 0.75, 1.0, 1.25, 1.5, 2.0]
                      .map((s) => PopupMenuItem(value: s, child: Text('${s}x')))
                      .toList(),
                  icon: const Icon(Icons.speed),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: controller.setAbRepeatStart,
                  icon: const Icon(Icons.looks_one_outlined, size: 18),
                  label: const Text('Set A'),
                ),
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: playerState.abRepeatStartIndex == null ? null : controller.setAbRepeatEnd,
                  icon: const Icon(Icons.looks_two_outlined, size: 18),
                  label: const Text('Set B'),
                ),
                if (playerState.hasAbRepeatRange) ...[
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Clear AB repeat',
                    onPressed: controller.clearAbRepeat,
                    icon: const Icon(Icons.close, color: AppColors.accentGold),
                  ),
                ],
              ],
            ),
            if (playerState.hasAbRepeatRange)
              Text(
                'Repeating Ayah ${playerState.abRepeatStartIndex! + 1}–${playerState.abRepeatEndIndex! + 1}',
                style: theme.textTheme.bodySmall?.copyWith(color: AppColors.accentGold),
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
