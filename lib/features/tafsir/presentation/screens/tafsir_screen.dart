import '../../../../core/localization/app_language.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../audio/presentation/providers/reciter_providers.dart';
import '../../../audio/presentation/utils/audio_track_builder.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../notes/presentation/screens/note_editor_sheet.dart';
import '../../../reader/presentation/providers/reader_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/tafsir_providers.dart';
import '../widgets/tafsir_source_dropdown.dart';
import '../widgets/word_by_word_view.dart';

class TafsirScreen extends ConsumerWidget {
  final int surahNumber;
  final int ayahNumberInSurah;

  const TafsirScreen({super.key, required this.surahNumber, required this.ayahNumberInSurah});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(surahDetailProvider(surahNumber));
    final fontSize = ref.watch(tafsirFontSizeProvider);
    final readerMode = ref.watch(tafsirReaderModeProvider);
    final sourcesAsync = ref.watch(tafsirSourcesProvider);
    final preferredSourceId = ref.watch(preferredTafsirSourceProvider);

    final content = Scaffold(
      appBar: AppBar(
        title: Text('Tafsir $surahNumber:$ayahNumberInSurah'),
        actions: [
          IconButton(
            tooltip: 'Decrease font size',
            // tafsirFontSizeProvider re-derives from settingsNotifierProvider,
            // so persisting here keeps it in sync with Settings and the
            // Surah/Juz readers instead of drifting independently.
            onPressed: () =>
                ref.read(settingsNotifierProvider.notifier).setArabicFontSize((fontSize - 2).clamp(16, 40)),
            icon: const Icon(Icons.text_decrease),
          ),
          IconButton(
            tooltip: 'Increase font size',
            onPressed: () =>
                ref.read(settingsNotifierProvider.notifier).setArabicFontSize((fontSize + 2).clamp(16, 40)),
            icon: const Icon(Icons.text_increase),
          ),
          IconButton(
            tooltip: readerMode ? 'Exit Reader Mode' : 'Reader Mode',
            onPressed: () => ref.read(tafsirReaderModeProvider.notifier).state = !readerMode,
            icon: Icon(readerMode ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
          ),
        ],
      ),
      body: detail.when(
        data: (d) {
          final ayahIndex = d.ayahs.indexWhere((a) => a.numberInSurah == ayahNumberInSurah);
          if (ayahIndex == -1) {
            return ErrorRetryView(
              message: 'This Ayah could not be found in this Surah.',
              onRetry: () => ref.invalidate(surahDetailProvider(surahNumber)),
            );
          }
          final ayah = d.ayahs[ayahIndex];
          final verseKey = '$surahNumber:$ayahNumberInSurah';
          final playerState = ref.watch(audioPlayerControllerProvider);
          final isPlaying = playerState.currentTrack?.globalAyahNumber == ayah.globalNumber;
          final isBookmarked = ref.watch(isBookmarkedProvider(ayah.globalNumber));
          final wordsAsync = ref.watch(wordByWordProvider(verseKey));
          final theme = Theme.of(context);
          final isDark = theme.brightness == Brightness.dark;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.sm,
              AppSpacing.lg,
              AppSpacing.xxxl,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      tooltip: 'Previous Ayah',
                      onPressed: ayahIndex > 0
                          ? () => context.pushReplacementTafsir(surahNumber, d.ayahs[ayahIndex - 1].numberInSurah)
                          : null,
                      icon: const Icon(Icons.arrow_back_ios_new),
                    ),
                    Text(d.nameEnglish, style: theme.textTheme.titleMedium),
                    IconButton(
                      tooltip: 'Next Ayah',
                      onPressed: ayahIndex < d.ayahs.length - 1
                          ? () => context.pushReplacementTafsir(surahNumber, d.ayahs[ayahIndex + 1].numberInSurah)
                          : null,
                      icon: const Icon(Icons.arrow_forward_ios),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                Container(
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: AppRadius.lgRadius,
                    border: Border(
                      left: BorderSide(color: AppColors.accentGold, width: 4),
                    ),
                    boxShadow: AppShadows.card(dark: isDark),
                  ),
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        ayah.arabicText,
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                        style: AppTextStyles.arabicAyah(fontSize: fontSize, height: 1.9),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(ayah.translationText, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.05, end: 0),

                const SizedBox(height: AppSpacing.md),
                wordsAsync.when(
                  data: (words) => words.isEmpty
                      ? const SizedBox.shrink()
                      : WordByWordView(words: words),
                  loading: () => const AppSkeleton(height: 60),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: AppSpacing.sm),

                PremiumCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        tooltip: isPlaying ? 'Pause' : 'Play recitation',
                        onPressed: () {
                          if (isPlaying) {
                            ref.read(audioPlayerControllerProvider.notifier).togglePlayPause();
                          } else {
                            final reciter = ref.read(selectedReciterProvider);
                            final queue = AudioTrackBuilder.fromSurahDetail(d, reciter.edition);
                            ref.read(audioPlayerControllerProvider.notifier).playQueue(queue, startIndex: ayahIndex);
                          }
                        },
                        icon: Icon(
                          isPlaying ? Icons.pause_circle_filled : Icons.play_circle_outline,
                          size: 32,
                          color: AppColors.primary,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Bookmark',
                        onPressed: () => ref.read(bookmarksNotifierProvider.notifier).toggle(
                              BookmarkedAyah(
                                globalAyahNumber: ayah.globalNumber,
                                surahNumber: d.number,
                                surahNameEnglish: d.nameEnglish,
                                surahNameArabic: d.nameArabic,
                                ayahNumberInSurah: ayah.numberInSurah,
                                arabicText: ayah.arabicText,
                                translationText: ayah.translationText,
                                createdAt: DateTime.now(),
                              ),
                            ),
                        icon: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          color: isBookmarked ? AppColors.accentGold : null,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Share',
                        onPressed: () => Share.share('${ayah.arabicText}\n\n${ayah.translationText}\n\n— ${d.nameEnglish} : $ayahNumberInSurah'),
                        icon: const Icon(Icons.share_outlined),
                      ),
                      IconButton(
                        tooltip: 'Copy',
                        onPressed: () => Clipboard.setData(
                          ClipboardData(text: '${ayah.arabicText}\n\n${ayah.translationText}'),
                        ),
                        icon: const Icon(Icons.copy_outlined),
                      ),
                      IconButton(
                        tooltip: 'Add note',
                        onPressed: () => NoteEditorSheet.show(
                          context,
                          globalAyahNumber: ayah.globalNumber,
                          surahNumber: d.number,
                          surahNameEnglish: d.nameEnglish,
                          ayahNumberInSurah: ayah.numberInSurah,
                        ),
                        icon: const Icon(Icons.note_add_outlined),
                      ),
                      IconButton(
                        tooltip: 'Surah introduction',
                        onPressed: () => context.pushSurahIntroduction(surahNumber),
                        icon: const Icon(Icons.info_outline),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 250.ms, delay: 60.ms),

                const SizedBox(height: AppSpacing.xl),
                Text('Tafsir', style: theme.textTheme.headlineSmall)
                    .animate()
                    .fadeIn(duration: 250.ms, delay: 100.ms),
                const SizedBox(height: AppSpacing.sm),
                sourcesAsync.when(
                  data: (sources) {
                    if (sources.isEmpty) {
                      return Text(
                        'No Tafsir sources are currently available.',
                        style: theme.textTheme.bodyMedium,
                      );
                    }
                    // With no saved choice, Urdu users get an Urdu tafsir first.
                    final urduSource = ref.watch(appLanguageProvider) == AppLanguage.ur
                        ? sources.where((s) => s.languageName.toLowerCase() == 'urdu').firstOrNull
                        : null;
                    final selectedId = preferredSourceId ?? urduSource?.id ?? sources.first.id;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TafsirSourceDropdown(
                          sources: sources,
                          selectedId: selectedId,
                          onChanged: (id) => ref.read(preferredTafsirSourceProvider.notifier).select(id),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Consumer(
                          builder: (context, ref, _) {
                            final tafsirAsync = ref.watch(
                              tafsirContentProvider((resourceId: selectedId, verseKey: verseKey)),
                            );
                            return tafsirAsync.when(
                              data: (tafsir) => PremiumCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tafsir.text,
                                      style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
                                    ),
                                    const SizedBox(height: AppSpacing.md),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.md,
                                        vertical: AppSpacing.xs,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.08),
                                        borderRadius: AppRadius.smRadius,
                                      ),
                                      child: Text(
                                        'Source: ${tafsir.resourceName}${tafsir.authorName.isNotEmpty ? ' — ${tafsir.authorName}' : ''}',
                                        style: theme.textTheme.labelLarge?.copyWith(
                                              color: AppColors.primary,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.05, end: 0),
                              loading: () => AppSkeleton(height: 160, borderRadius: AppRadius.lgRadius),
                              error: (error, _) => ErrorRetryView(
                                message: 'Could not load Tafsir for this Ayah. Check your connection.',
                                onRetry: () => ref.invalidate(
                                  tafsirContentProvider((resourceId: selectedId, verseKey: verseKey)),
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    );
                  },
                  loading: () => AppSkeleton(height: 220, borderRadius: AppRadius.lgRadius),
                  error: (error, _) => ErrorRetryView(
                    message: 'Could not load Tafsir sources. Check your connection.',
                    onRetry: () => ref.invalidate(tafsirSourcesProvider),
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSkeleton(height: 140, borderRadius: AppRadius.lgRadius),
              const SizedBox(height: AppSpacing.lg),
              AppSkeleton(height: 160, borderRadius: AppRadius.lgRadius),
            ],
          ),
        ),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load this Surah. Check your connection.',
          onRetry: () => ref.invalidate(surahDetailProvider(surahNumber)),
        ),
      ),
    );

    if (!readerMode) return content;

    return Theme(
      data: ThemeData.dark(useMaterial3: true).copyWith(
        textTheme: AppTextStyles.textTheme(Colors.white70),
      ),
      child: content,
    );
  }
}
