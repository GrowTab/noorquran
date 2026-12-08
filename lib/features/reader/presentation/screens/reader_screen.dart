import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/ayah_card.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../audio/presentation/providers/audio_player_state.dart';
import '../../../audio/presentation/providers/reciter_providers.dart';
import '../../../audio/presentation/utils/audio_track_builder.dart';
import '../../../listening_experience/presentation/providers/listening_session_controller.dart';
import '../../../listening_experience/presentation/providers/listening_session_state.dart';
import '../../../listening_experience/presentation/providers/listening_settings_providers.dart';
import '../../../translations/presentation/providers/translation_providers.dart';
import '../../../bookmark/domain/entities/bookmarked_ayah.dart';
import '../../../bookmark/presentation/providers/bookmark_providers.dart';
import '../../../collections/domain/entities/collection.dart';
import '../../../collections/presentation/widgets/collection_picker_sheet.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../notes/presentation/screens/note_editor_sheet.dart';
import '../../../reading_progress/presentation/providers/reading_progress_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../sharing/presentation/screens/verse_share_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../word_audio/presentation/widgets/word_aware_arabic_text.dart';
import '../../domain/entities/ayah.dart';
import '../../domain/entities/surah_detail.dart';
import '../providers/reader_providers.dart';

const _totalSurahs = 114;

class ReaderScreen extends ConsumerStatefulWidget {
  final int surahNumber;

  final int? initialAyahNumber;

  const ReaderScreen({super.key, required this.surahNumber, this.initialAyahNumber});

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  final Map<int, GlobalKey> _ayahKeys = {};
  final ScrollController _scrollController = ScrollController();
  Timer? _saveDebounce;
  Timer? _resumeFollowTimer;
  bool _didInitialScroll = false;
  bool _didInitialSave = false;

  bool _followAudio = true;

  bool _isAutoScrolling = false;

  int? _lastFollowedAyah;

  GlobalKey _keyFor(int globalAyahNumber) => _ayahKeys.putIfAbsent(globalAyahNumber, () => GlobalKey());

  @override
  void dispose() {
    _saveDebounce?.cancel();
    _resumeFollowTimer?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  void _saveProgress(SurahDetail d, Ayah ayah) {
    ref.read(lastReadNotifierProvider.notifier).updatePosition(
          surahNumber: d.number,
          surahNameArabic: d.nameArabic,
          surahNameEnglish: d.nameEnglish,
          ayahNumber: ayah.numberInSurah,
          page: ayah.page,
        );
  }

  Ayah? _findVisibleAyah(SurahDetail d) {
    for (final ayah in d.ayahs) {
      final renderObject = _ayahKeys[ayah.globalNumber]?.currentContext?.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.attached) continue;
      final top = renderObject.localToGlobal(Offset.zero).dy;
      if (top >= 0) return ayah;
    }
    return d.ayahs.isEmpty ? null : d.ayahs.first;
  }

  void _scheduleSave(SurahDetail d) {
    _saveDebounce?.cancel();
    _saveDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final visible = _findVisibleAyah(d);
      if (visible != null) _saveProgress(d, visible);
    });
  }

  void _scrollToInitialAyah(SurahDetail d) {
    if (_didInitialScroll) return;
    final target = widget.initialAyahNumber;
    if (target == null) return;
    _didInitialScroll = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Ayah? match;
      for (final a in d.ayahs) {
        if (a.numberInSurah == target) {
          match = a;
          break;
        }
      }
      final context = match == null ? null : _ayahKeys[match.globalNumber]?.currentContext;
      if (context == null) return;
      Scrollable.ensureVisible(context, duration: const Duration(milliseconds: 300));
      _lastFollowedAyah = match?.globalNumber;
    });
  }

  void _pauseFollowTemporarily({Duration duration = const Duration(seconds: 4)}) {
    setState(() => _followAudio = false);
    _resumeFollowTimer?.cancel();
    _resumeFollowTimer = Timer(duration, () {
      if (!mounted) return;
      setState(() => _followAudio = true);
      final track = ref.read(audioPlayerControllerProvider).currentTrack;
      if (track != null) _followActiveAyah(track.globalAyahNumber);
    });
  }

  void _followNow() {
    _resumeFollowTimer?.cancel();
    setState(() => _followAudio = true);
    final track = ref.read(audioPlayerControllerProvider).currentTrack;
    if (track != null) _followActiveAyah(track.globalAyahNumber);
  }

  void _followActiveAyah(int globalAyahNumber) {
    if (_lastFollowedAyah == globalAyahNumber) return;
    _lastFollowedAyah = globalAyahNumber;
    if (!_followAudio) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      final renderObject = _ayahKeys[globalAyahNumber]?.currentContext?.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.attached) return;

      final viewport = RenderAbstractViewport.of(renderObject);
      final position = _scrollController.position;
      final current = position.pixels;

      final revealTop = viewport.getOffsetToReveal(renderObject, 0.0).offset;
      final revealBottom = viewport.getOffsetToReveal(renderObject, 1.0).offset;
      final lo = revealBottom < revealTop ? revealBottom : revealTop;
      final hi = revealBottom < revealTop ? revealTop : revealBottom;
      final fullyVisible = current >= lo - 0.5 && current <= hi + 0.5;
      if (fullyVisible) return;

      final target = viewport.getOffsetToReveal(renderObject, 0.5).offset.clamp(
            position.minScrollExtent,
            position.maxScrollExtent,
          );

      _isAutoScrolling = true;
      _scrollController
          .animateTo(target, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut)
          .whenComplete(() => _isAutoScrolling = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(surahDetailProvider(widget.surahNumber));
    final fontSize = ref.watch(readerFontSizeProvider);
    final playerState = ref.watch(audioPlayerControllerProvider);
    final currentTrack = playerState.currentTrack;
    final settings = ref.watch(settingsNotifierProvider);

    ref.listen<AudioPlayerState>(audioPlayerControllerProvider, (previous, next) {
      final nextAyah = next.currentTrack?.globalAyahNumber;
      if (nextAyah == null) return;
      if (previous != null && previous.currentTrack?.globalAyahNumber == nextAyah) return;
      if (previous == null) {
        _lastFollowedAyah = nextAyah;
        return;
      }
      _followActiveAyah(nextAyah);
    });

    detail.whenData((d) {

      if (!_didInitialSave && widget.initialAyahNumber == null) {
        _didInitialSave = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (d.ayahs.isNotEmpty) _saveProgress(d, d.ayahs.first);
        });
      }
      _scrollToInitialAyah(d);
    });

    return Scaffold(
      appBar: AppBar(
        title: detail.when(
          data: (d) => Text(d.nameEnglish),
          loading: () => const Text('Loading…'),
          error: (error, stack) => const Text('Surah'),
        ),
        actions: [
          IconButton(
            tooltip: 'Decrease font size',
            // readerFontSizeProvider re-derives from settingsNotifierProvider
            // (see reader_providers.dart), so persisting here is what makes
            // this stick across restarts and stay in sync with the Settings
            // screen and the Juz/Tafsir readers, instead of drifting into
            // three independent, unsaved font sizes.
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
            tooltip: 'Mark Surah as read',
            onPressed: detail.maybeWhen(
              data: (d) => () {
                ref
                    .read(readingProgressNotifierProvider.notifier)
                    .logAyahsRead(d.ayahs.map((a) => a.globalNumber).toList());

                final nextSurah = d.number + 1;
                if (nextSurah > _totalSurahs) return;

                context.replaceSurah(nextSurah);
              },
              orElse: () => null,
            ),
            icon: const Icon(Icons.check_circle_outline),
          ),
        ],
      ),
      floatingActionButton: (!_followAudio && currentTrack != null)
          ? FloatingActionButton.extended(
              onPressed: _followNow,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.my_location_rounded),
              label: const Text('Follow Audio'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            )
          : null,
      body: detail.when(
        data: (d) => NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollStartNotification && notification.dragDetails != null) {

              _pauseFollowTemporarily();
            } else if (notification is ScrollEndNotification && !_isAutoScrolling) {
              _scheduleSave(d);
            }
            return false;
          },
          child: Column(
            children: [
              const _ListeningStatusBanner(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text(
                  d.nameArabic,
                  style: AppTextStyles.arabicAyah(fontSize: 30, height: 1, color: AppColors.accentGold),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
                  itemCount: d.ayahs.length,
                  itemBuilder: (context, index) {
                    final ayah = d.ayahs[index];
                    final isPlaying = currentTrack != null && currentTrack.globalAyahNumber == ayah.globalNumber;
                    final isBookmarked = ref.watch(isBookmarkedProvider(ayah.globalNumber));
                    return KeyedSubtree(
                      key: _keyFor(ayah.globalNumber),
                      child: AyahCard(
                        ayah: ayah,
                        surahNameEnglish: d.nameEnglish,
                        arabicFontSize: fontSize,
                        lineHeight: settings.lineHeight,
                        showTranslation: settings.showTranslation,
                        showVerseNumber: settings.showVerseNumbers,
                        isBookmarked: isBookmarked,
                        isPlaying: isPlaying,
                        arabicWidget: WordAwareArabicText(
                          key: ValueKey('words_${ayah.globalNumber}'),
                          ayah: ayah,
                          surahNumber: d.number,
                          fontSize: fontSize,
                          lineHeight: settings.lineHeight,
                          isActive: isPlaying,
                        ),
                        onPlay: () {
                          if (isPlaying) {
                            ref.read(audioPlayerControllerProvider.notifier).togglePlayPause();
                          } else {
                            final reciter = ref.read(selectedReciterProvider);
                            final queue = AudioTrackBuilder.fromSurahDetail(d, reciter.edition);
                            ref.read(listeningSessionControllerProvider.notifier).start(queue, startIndex: index);
                          }
                        },
                        onBookmark: () => ref.read(bookmarksNotifierProvider.notifier).toggle(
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
                        onTafsir: () => context.pushTafsir(d.number, ayah.numberInSurah),
                        onAddNote: () => NoteEditorSheet.show(
                          context,
                          globalAyahNumber: ayah.globalNumber,
                          surahNumber: d.number,
                          surahNameEnglish: d.nameEnglish,
                          ayahNumberInSurah: ayah.numberInSurah,
                        ),
                        onAddToCollection: () => CollectionPickerSheet.show(
                          context,
                          ayah: CollectionAyah(
                            globalAyahNumber: ayah.globalNumber,
                            surahNumber: d.number,
                            surahNameEnglish: d.nameEnglish,
                            surahNameArabic: d.nameArabic,
                            ayahNumberInSurah: ayah.numberInSurah,
                            arabicText: ayah.arabicText,
                            translationText: ayah.translationText,
                            addedAt: DateTime.now(),
                          ),
                        ),
                        onShareAsImage: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => VerseShareScreen(
                              arabicText: ayah.arabicText,
                              translationText: ayah.translationText,
                              surahNameEnglish: d.nameEnglish,
                              ayahNumberInSurah: ayah.numberInSurah,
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
        loading: () => ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.lg),
          itemCount: 6,
          itemBuilder: (context, index) => const Padding(
            padding: EdgeInsets.only(bottom: AppSpacing.md),
            child: AppSkeleton(height: 140),
          ),
        ),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load this Surah. Check your connection.',
          onRetry: () => ref.invalidate(surahDetailProvider(widget.surahNumber)),
        ),
      ),
    );
  }
}

/// Shows what the Listening Experience session is currently playing
/// (Arabic recitation vs. spoken translation) so the UI always reflects the
/// live playback phase, not just which mode was selected.
class _ListeningStatusBanner extends ConsumerWidget {
  const _ListeningStatusBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(listeningSessionControllerProvider);
    final track = session.currentTrack;
    if (!session.isActive || track == null) return const SizedBox.shrink();

    final translationLanguage =
        translationByIdentifier(ref.watch(listeningSettingsProvider).translationEdition).language;

    final (icon, label) = switch (session.phase) {
      ListeningStepPhase.playingArabic => ('🎙', 'Quran Recitation'),
      ListeningStepPhase.playingTranslation => ('🌍', '$translationLanguage Translation'),
      ListeningStepPhase.pausing => ('⏸', 'Pausing'),
      ListeningStepPhase.reflecting => ('🤲', 'Reflecting'),
      ListeningStepPhase.idle => ('▶', 'Listening'),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      color: AppColors.primary.withValues(alpha: 0.08),
      child: Row(
        children: [
          Text('$icon ', style: const TextStyle(fontSize: 16)),
          Expanded(
            child: Text(
              '$label · ${track.surahNameEnglish} · Ayah ${track.ayahNumberInSurah}',
              style: const TextStyle(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
