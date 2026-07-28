import 'package:flutter/material.dart' hide RepeatMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/constants/juz_boundaries.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../listening_experience/domain/entities/listening_mode.dart';
import '../../../listening_experience/presentation/providers/listening_session_controller.dart';
import '../../../listening_experience/presentation/providers/listening_session_state.dart';
import '../../../listening_experience/presentation/providers/listening_settings_providers.dart';
import '../../../reader/presentation/providers/reader_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../translations/presentation/providers/translation_providers.dart';
import '../../../translations/presentation/widgets/premium_translation_language_selector.dart';
import '../../domain/entities/repeat_mode.dart';
import '../providers/audio_player_controller.dart';
import '../providers/reciter_providers.dart';
import '../widgets/cast_button.dart';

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
  const NowPlayingScreen({super.key, this.showBackButton = true});

  /// Whether to show the back button in the header.
  ///
  /// False when opened from the home-screen widget deep link, since that
  /// entry point has no prior in-app screen to return to.
  final bool showBackButton;

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen> {
  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  /// Switches between plain Arabic playback and the Listening Experience
  /// session (Arabic then translation audio per ayah), sharing the same
  /// persisted [listeningSettingsProvider] mode used by Listening Experience
  /// Settings so the two stay in sync.
  Future<void> _setPlaybackMode(ListeningMode mode) async {
    final playerState = ref.read(audioPlayerControllerProvider);
    final playerNotifier = ref.read(audioPlayerControllerProvider.notifier);
    final session = ref.read(listeningSessionControllerProvider);
    final sessionNotifier = ref.read(listeningSessionControllerProvider.notifier);
    final settingsNotifier = ref.read(listeningSettingsProvider.notifier);

    if (mode == ListeningMode.quranToTranslation) {
      await settingsNotifier.setMode(ListeningMode.quranToTranslation);
      // A non-`none` just_audio loop mode never emits `completed`, which
      // the session waits on for every ayah — force it off first or the
      // session hangs on the very first ayah.
      await playerNotifier.setRepeatMode(RepeatMode.none);
      playerNotifier.clearAbRepeat();
      await sessionNotifier.start(playerState.queue, startIndex: playerState.currentIndex);
    } else {
      await settingsNotifier.setMode(ListeningMode.quranOnly);
      final queue = session.queue.isNotEmpty ? session.queue : playerState.queue;
      final index = session.isActive ? session.currentIndex : playerState.currentIndex;
      await sessionNotifier.stop();
      await playerNotifier.playQueue(queue, startIndex: index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final playerState = ref.watch(audioPlayerControllerProvider);
    final controller = ref.read(audioPlayerControllerProvider.notifier);
    final session = ref.watch(listeningSessionControllerProvider);
    final sessionNotifier = ref.read(listeningSessionControllerProvider.notifier);
    final isTranslationMode = session.isActive;
    final track = isTranslationMode ? (session.currentTrack ?? playerState.currentTrack) : playerState.currentTrack;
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
    final readerTranslationEdition = ref.watch(readerTranslationEditionProvider);
    final listeningSettings = ref.watch(listeningSettingsProvider);
    final queueLength = isTranslationMode ? session.queue.length : playerState.queue.length;
    final queueItems = isTranslationMode ? session.queue : playerState.queue;
    final currentQueueIndex = isTranslationMode ? session.currentIndex : playerState.currentIndex;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxl, vertical: AppSpacing.md),
          // Scrollable so extra content (e.g. the translation block that only
          // appears in Quran -> Translation mode) can never overflow the
          // screen on smaller devices or larger text scales — it just
          // scrolls instead of clipping/crashing with a RenderFlex overflow.
          child: SingleChildScrollView(
            child: Column(
              children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.showBackButton)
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
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 160),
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
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        track.arabicText.isEmpty ? track.surahNameArabic : track.arabicText,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.arabicAyah(fontSize: 28, color: theme.colorScheme.onSurface),
                      ),
                      if (playerState.isCasting) ...[
                        const SizedBox(height: AppSpacing.lg),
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
              const SizedBox(height: AppSpacing.xl),
              Text(track.surahNameArabic, style: AppTextStyles.arabicAyah(fontSize: 32, color: AppColors.accentGold)),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Ayah ${currentQueueIndex + 1} of $queueLength',
                style: theme.textTheme.labelMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: _DropdownPill<ListeningMode>(
                      value: isTranslationMode ? ListeningMode.quranToTranslation : ListeningMode.quranOnly,
                      items: [
                        (ListeningMode.quranOnly, ListeningMode.quranOnly.title),
                        (ListeningMode.quranToTranslation, ListeningMode.quranToTranslation.title),
                      ],
                      onChanged: _setPlaybackMode,
                    ),
                  ),
                  if (isTranslationMode) ...[
                    const SizedBox(width: AppSpacing.sm),
                    PremiumTranslationLanguageSelector(
                      selectedIdentifier: readerTranslationEdition,
                      onChanged: (identifier) {
                        ref.read(settingsNotifierProvider.notifier).setTranslationEdition(identifier);
                        ref.read(readerTranslationEditionProvider.notifier).state = identifier;
                        controller.setTranslationEdition(identifier);
                        ref.read(listeningSettingsProvider.notifier).setTranslationEdition(identifier);
                      },
                    ),
                  ],
                ],
              ),
              if (isTranslationMode) ...[
                const SizedBox(height: AppSpacing.md),
                Text(
                  switch (session.phase) {
                    ListeningStepPhase.playingArabic => '🎙 Quran Recitation',
                    ListeningStepPhase.playingTranslation =>
                      '🌍 ${translationByIdentifier(listeningSettings.translationEdition).language} Translation',
                    ListeningStepPhase.pausing => '⏸ Pausing',
                    ListeningStepPhase.reflecting => '🤲 Reflecting',
                    ListeningStepPhase.idle => '▶ Listening',
                  },
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelMedium?.copyWith(color: AppColors.accentGold, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  track.translationText.isEmpty ? 'Translation not available for this ayah.' : track.translationText,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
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
                    onPressed: isTranslationMode ? sessionNotifier.skipToPrevious : controller.seekToPrevious,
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
                    onPressed: isTranslationMode ? sessionNotifier.skipToNext : controller.seekToNext,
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
                    onTap: isTranslationMode
                        ? () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Repeat is not available while playing with translation.')),
                            )
                        : () {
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
                          itemCount: queueItems.length,
                          itemBuilder: (context, index) {
                            final item = queueItems[index];
                            final isCurrent = index == currentQueueIndex;
                            return ListTile(
                              selected: isCurrent,
                              title: Text('${item.surahNameEnglish} : ${item.ayahNumberInSurah}'),
                              trailing: isCurrent ? const Icon(Icons.equalizer_rounded, color: AppColors.accentGold) : null,
                              onTap: () {
                                if (isTranslationMode) {
                                  sessionNotifier.jumpTo(index);
                                } else {
                                  controller.playQueue(queueItems, startIndex: index);
                                }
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
      ),
    );
  }
}

class _DropdownPill<T> extends StatelessWidget {
  const _DropdownPill({
    required this.value,
    required this.items,
    required this.onChanged,
    super.key,
  });

  final T value;
  final List<(T, String)> items;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(999),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          borderRadius: BorderRadius.circular(16),
          icon: const Icon(Icons.expand_more_rounded, size: 18),
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
          ),
          items: [
            for (final entry in items) DropdownMenuItem(value: entry.$1, child: Text(entry.$2)),
          ],
          onChanged: (newValue) {
            if (newValue != null) onChanged(newValue);
          },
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
