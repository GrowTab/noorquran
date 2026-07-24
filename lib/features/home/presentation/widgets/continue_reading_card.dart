import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../common/widgets/progress_ring.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../domain/entities/last_read.dart';

class ContinueReadingCard extends ConsumerWidget {
  final LastRead? lastRead;
  final VoidCallback onTap;
  final int currentJuz;

  const ContinueReadingCard({
    super.key,
    required this.lastRead,
    required this.onTap,
    this.currentJuz = 1,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final progress = ((lastRead?.page ?? 0) / 604).clamp(0.0, 1.0);
    final percent = (progress * 100).round();

    final audioState = ref.watch(audioPlayerControllerProvider);
    final surahNumber = lastRead?.surahNumber ?? 1;
    final isThisSurahLoaded = audioState.currentTrack?.surahNumber == surahNumber;
    final isPlayingThis = isThisSurahLoaded && audioState.isPlaying;
    final isBuffering = isThisSurahLoaded && audioState.isBuffering;

    return PremiumCard(
      onTap: onTap,
      child: Row(
        children: [
          ProgressRing(
            progress: lastRead == null ? 0 : progress,
            size: 52,
            strokeWidth: 4,
            center: Text(
              '$percent%',
              style: theme.textTheme.labelSmall?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lastRead == null ? 'Start Reading' : lastRead!.surahNameEnglish,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  lastRead == null
                      ? 'Al-Fatihah'
                      : 'Juz $currentJuz • Ayah ${lastRead!.ayahNumber}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          InkWell(
            onTap: () => _handlePlayTap(ref, isPlayingThis, isThisSurahLoaded, surahNumber),
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
              child: isBuffering
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Icon(
                      isPlayingThis ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: Colors.white,
                    ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, end: 0);
  }

  void _handlePlayTap(WidgetRef ref, bool isPlayingThis, bool isThisSurahLoaded, int surahNumber) {
    final controller = ref.read(audioPlayerControllerProvider.notifier);
    if (isPlayingThis || isThisSurahLoaded) {
      controller.togglePlayPause();
    } else {
      controller.playSurah(surahNumber, startAyahNumber: lastRead?.ayahNumber ?? 1);
    }
  }
}
