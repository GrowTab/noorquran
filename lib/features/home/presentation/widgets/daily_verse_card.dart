import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/audio_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../audio/domain/entities/audio_track.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../audio/presentation/providers/reciter_providers.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../../reader/domain/entities/surah_detail.dart';
import '../../../reader/presentation/providers/reader_providers.dart';
import '../../../sharing/presentation/screens/verse_share_screen.dart';
import '../../domain/entities/daily_verse.dart';

class DailyVerseCard extends ConsumerWidget {
  final DailyVerse verse;

  const DailyVerseCard({super.key, required this.verse});

  Ayah? _findAyah(SurahDetail detail) {
    for (final ayah in detail.ayahs) {
      if (ayah.numberInSurah == verse.ayahNumberInSurah) return ayah;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailAsync = ref.watch(surahDetailProvider(verse.surahNumber));
    final detail = detailAsync.valueOrNull;
    final ayah = detail == null ? null : _findAyah(detail);

    final audioState = ref.watch(audioPlayerControllerProvider);
    final isThisPlaying = ayah != null && audioState.currentTrack?.globalAyahNumber == ayah.globalNumber && audioState.isPlaying;
    final isBookmarked = ayah != null && ref.watch(isBookmarkedProvider(ayah.globalNumber));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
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
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: AppRadius.smRadius,
                ),
                child: Text(
                  'VERSE OF THE DAY',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _share(context, ayah?.translationText ?? verse.translationText),
                icon: const Icon(Icons.share_outlined, color: Colors.white, size: 20),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(6),
              ),
              IconButton(
                onPressed: ayah == null ? null : () => _toggleBookmark(ref, detail!, ayah),
                icon: Icon(
                  isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(6),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            verse.arabicText,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.arabicAyah(fontSize: 24, color: AppColors.accentGold),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '"${ayah?.translationText ?? verse.translationText}"',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.92),
              fontSize: 15,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            '${verse.surahNameEnglish.toUpperCase()} • AYAH ${verse.ayahNumberInSurah}',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.accentGold,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: ayah == null ? null : () => _playOrPause(ref, ayah, detail!, isThisPlaying),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryDark,
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
                elevation: 0,
              ),
              icon: Icon(isThisPlaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded, size: 20),
              label: Text(isThisPlaying ? 'Pause' : 'Listen Recitation', style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms, delay: 100.ms).slideY(begin: 0.08, end: 0);
  }

  void _share(BuildContext context, String translationText) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VerseShareScreen(
          arabicText: verse.arabicText,
          translationText: translationText,
          surahNameEnglish: verse.surahNameEnglish,
          ayahNumberInSurah: verse.ayahNumberInSurah,
        ),
      ),
    );
  }

  void _toggleBookmark(WidgetRef ref, SurahDetail detail, Ayah ayah) {
    ref.read(bookmarksNotifierProvider.notifier).toggle(
          BookmarkedAyah(
            globalAyahNumber: ayah.globalNumber,
            surahNumber: detail.number,
            surahNameEnglish: detail.nameEnglish,
            surahNameArabic: detail.nameArabic,
            ayahNumberInSurah: ayah.numberInSurah,
            arabicText: ayah.arabicText,
            translationText: ayah.translationText,
            createdAt: DateTime.now(),
          ),
        );
  }

  void _playOrPause(WidgetRef ref, Ayah ayah, SurahDetail detail, bool isThisPlaying) {
    final controller = ref.read(audioPlayerControllerProvider.notifier);
    if (isThisPlaying) {
      controller.togglePlayPause();
      return;
    }
    final reciter = ref.read(selectedReciterProvider);
    final track = AudioTrack(
      globalAyahNumber: ayah.globalNumber,
      surahNumber: detail.number,
      surahNameEnglish: detail.nameEnglish,
      surahNameArabic: detail.nameArabic,
      ayahNumberInSurah: ayah.numberInSurah,
      audioUrl: AudioConstants.ayahAudioUrl(ayah.globalNumber, reciter.edition),
      translationText: ayah.translationText,
    );
    controller.playSingleAndWaitCompletion(track);
  }
}
