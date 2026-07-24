import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/juz_boundaries.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../domain/entities/repeat_mode.dart';
import '../providers/audio_player_controller.dart';
import '../providers/reciter_providers.dart';
import '../widgets/cast_button.dart';
import '../widgets/islamic_pattern_art.dart';

enum _NowPlayingTab { quranOnly, translation, learning }

int? _juzForAyah(int surahNumber, int ayahNumberInSurah) {
  for (var i = kJuzStarts.length - 1; i >= 0; i--) {
    final start = kJuzStarts[i];
    if (surahNumber > start.surahNumber || (surahNumber == start.surahNumber && ayahNumberInSurah >= start.ayahNumber)) {
      return i + 1;
    }
  }
  return null;
}

class NowPlayingScreen extends ConsumerStatefulWidget {
  const NowPlayingScreen({super.key});

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen> {
  _NowPlayingTab _tab = _NowPlayingTab.quranOnly;

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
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
    final reciter = ref.watch(selectedReciterProvider);
    final juzNumber = _juzForAyah(track.surahNumber, track.ayahNumberInSurah);
    final isFavorite = ref.watch(isBookmarkedProvider(track.globalAyahNumber));

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.md),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'NOW PLAYING',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              letterSpacing: 1.2,
                            ),
                          ),
                          Text(
                            'Surah ${track.surahNameEnglish}',
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const CastButton(),
                  IconButton(
                    tooltip: 'Favorite',
                    onPressed: () => ref.read(bookmarksNotifierProvider.notifier).toggle(
                          BookmarkedAyah(
                            globalAyahNumber: track.globalAyahNumber,
                            surahNumber: track.surahNumber,
                            surahNameEnglish: track.surahNameEnglish,
                            surahNameArabic: track.surahNameArabic,
                            ayahNumberInSurah: track.ayahNumberInSurah,
                            arabicText: track.surahNameArabic,
                            translationText: track.translationText,
                            createdAt: DateTime.now(),
                          ),
                        ),
                    icon: Icon(
                      isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFavorite ? AppColors.accentGold : null,
                    ),
                  ),
                  PopupMenuButton<Duration?>(
                    tooltip: 'Sleep timer',
                    onSelected: controller.setSleepTimer,
                    itemBuilder: (context) => [
                      for (final minutes in const [5, 10, 15, 30, 45, 60])
                        PopupMenuItem(value: Duration(minutes: minutes), child: Text('$minutes minutes')),
                      if (playerState.hasSleepTimer) const PopupMenuItem(value: null, child: Text('Cancel timer')),
                    ],
                    icon: Icon(
                      playerState.hasSleepTimer ? Icons.bedtime_rounded : Icons.bedtime_outlined,
                      color: playerState.hasSleepTimer ? AppColors.accentGold : null,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Share',
                    onPressed: () => Share.share(
                      '${track.surahNameArabic}\n\n${track.translationText}\n\n— ${track.surahNameEnglish} : ${track.ayahNumberInSurah}',
                    ),
                    icon: const Icon(Icons.share_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Reciter', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                          const SizedBox(height: 2),
                          Text(
                            reciter.name,
                            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (juzNumber != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    Chip(
                      label: Text('Juz $juzNumber'),
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      labelStyle: theme.textTheme.labelMedium?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                      side: BorderSide.none,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: theme.colorScheme.shadow.withValues(alpha: 0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IslamicPatternArt(size: 160, color: AppColors.accentGold),
                        const SizedBox(height: AppSpacing.lg),
                        Text(
                          'Quran Ayat is playing',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.accentGold,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          track.surahNameEnglish,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (playerState.isCasting) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.cast_connected_rounded, size: 16, color: AppColors.accentGold),
                              const SizedBox(width: AppSpacing.xs),
                              Text(
                                'Casting to ${playerState.castDeviceName ?? 'device'}',
                                style: theme.textTheme.bodySmall?.copyWith(color: AppColors.accentGold),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(track.surahNameArabic, style: AppTextStyles.arabicAyah(fontSize: 32, color: AppColors.accentGold)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Ayah ${track.ayahNumberInSurah} of ${playerState.queue.length}',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    for (final entry in const [
                      (_NowPlayingTab.quranOnly, 'Quran Only'),
                      (_NowPlayingTab.translation, 'Translation'),
                      (_NowPlayingTab.learning, 'Learning'),
                    ])
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _tab = entry.$1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: _tab == entry.$1 ? theme.colorScheme.surface : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: _tab == entry.$1
                                  ? [BoxShadow(color: theme.colorScheme.shadow.withValues(alpha: 0.08), blurRadius: 8)]
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              entry.$2,
                              style: theme.textTheme.labelMedium?.copyWith(
                                fontWeight: _tab == entry.$1 ? FontWeight.w700 : FontWeight.w500,
                                color: _tab == entry.$1 ? AppColors.primary : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              if (_tab == _NowPlayingTab.translation) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  track.translationText.isEmpty ? 'Translation not available for this ayah.' : track.translationText,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ] else if (_tab == _NowPlayingTab.learning) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Learning notes for this ayah are coming soon.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 3,
                  activeTrackColor: theme.colorScheme.primary,
                  inactiveTrackColor: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                  thumbColor: AppColors.accentGold,
                  overlayColor: AppColors.accentGold.withValues(alpha: 0.15),
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
                ),
                child: Slider(
                  value: position.inMilliseconds.toDouble().clamp(0, duration.inMilliseconds.toDouble().clamp(1, double.infinity)),
                  max: duration.inMilliseconds.toDouble().clamp(1, double.infinity),
                  onChanged: (value) => controller.seek(Duration(milliseconds: value.toInt())),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(_formatDuration(position), style: theme.textTheme.labelMedium),
                  Text(_formatDuration(duration), style: theme.textTheme.labelMedium),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    tooltip: 'Rewind 10s',
                    onPressed: () => controller.seek(position - const Duration(seconds: 10)),
                    icon: const Icon(Icons.replay_10_rounded),
                  ),
                  IconButton(
                    iconSize: 34,
                    onPressed: controller.seekToPrevious,
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(colors: [AppColors.primary, AppColors.secondaryDark]),
                    ),
                    child: IconButton(
                      iconSize: 56,
                      color: Colors.white,
                      onPressed: controller.togglePlayPause,
                      icon: Icon(playerState.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded),
                    ),
                  ),
                  IconButton(
                    iconSize: 34,
                    onPressed: controller.seekToNext,
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
                  IconButton(
                    tooltip: 'Forward 10s',
                    onPressed: () => controller.seek(position + const Duration(seconds: 10)),
                    icon: const Icon(Icons.forward_10_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _BottomAction(
                    icon: switch (playerState.repeatMode) {
                      RepeatMode.none => Icons.repeat_rounded,
                      RepeatMode.repeatAyah => Icons.repeat_one_rounded,
                      RepeatMode.repeatSurah => Icons.repeat_on_rounded,
                    },
                    label: 'Repeat',
                    active: playerState.repeatMode != RepeatMode.none,
                    onTap: () {
                      final next = switch (playerState.repeatMode) {
                        RepeatMode.none => RepeatMode.repeatAyah,
                        RepeatMode.repeatAyah => RepeatMode.repeatSurah,
                        RepeatMode.repeatSurah => RepeatMode.none,
                      };
                      controller.setRepeatMode(next);
                    },
                  ),
                  _BottomAction(
                    icon: playerState.hasSleepTimer ? Icons.bedtime_rounded : Icons.bedtime_outlined,
                    label: 'Timer',
                    active: playerState.hasSleepTimer,
                    onTap: () => showModalBottomSheet(
                      context: context,
                      builder: (context) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final minutes in const [5, 10, 15, 30, 45, 60])
                              ListTile(
                                title: Text('$minutes minutes'),
                                onTap: () {
                                  controller.setSleepTimer(Duration(minutes: minutes));
                                  Navigator.of(context).pop();
                                },
                              ),
                            if (playerState.hasSleepTimer)
                              ListTile(
                                title: const Text('Cancel timer'),
                                onTap: () {
                                  controller.setSleepTimer(null);
                                  Navigator.of(context).pop();
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _BottomAction(
                    icon: Icons.speed_rounded,
                    label: '${playerState.speed}x',
                    active: playerState.speed != 1.0,
                    onTap: () => showModalBottomSheet(
                      context: context,
                      builder: (context) => SafeArea(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final s in const [0.5, 0.75, 1.0, 1.25, 1.5, 2.0])
                              ListTile(
                                title: Text('${s}x'),
                                onTap: () {
                                  controller.setSpeed(s);
                                  Navigator.of(context).pop();
                                },
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _BottomAction(
                    icon: Icons.queue_music_rounded,
                    label: 'Queue',
                    active: false,
                    onTap: () => showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      builder: (context) => DraggableScrollableSheet(
                        initialChildSize: 0.6,
                        expand: false,
                        builder: (context, scrollController) => ListView.builder(
                          controller: scrollController,
                          itemCount: playerState.queue.length,
                          itemBuilder: (context, index) {
                            final item = playerState.queue[index];
                            final isCurrent = index == playerState.currentIndex;
                            return ListTile(
                              selected: isCurrent,
                              title: Text('${item.surahNameEnglish} : ${item.ayahNumberInSurah}'),
                              trailing: isCurrent ? const Icon(Icons.equalizer_rounded, color: AppColors.accentGold) : null,
                              onTap: () {
                                controller.playQueue(playerState.queue, startIndex: index);
                                Navigator.of(context).pop();
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (playerState.hasAbRepeatRange) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Repeating Ayah ${playerState.abRepeatStartIndex! + 1}–${playerState.abRepeatEndIndex! + 1}',
                  style: theme.textTheme.bodySmall?.copyWith(color: AppColors.accentGold),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = active ? AppColors.accentGold : theme.colorScheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 2),
            Text(label, style: theme.textTheme.labelSmall?.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
