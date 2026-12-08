import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../audio/presentation/providers/audio_player_controller.dart';
import '../../../reader/domain/entities/ayah.dart';
import '../../domain/arabic_word_utils.dart';
import '../providers/word_audio_providers.dart';

/// Arabic text of one ayah where every word is tappable (plays that word) and
/// the word being recited is highlighted while this ayah is the active track.
class WordAwareArabicText extends ConsumerStatefulWidget {
  final Ayah ayah;
  final int surahNumber;
  final double fontSize;
  final double lineHeight;

  /// True when this ayah is the one the audio player is on.
  final bool isActive;

  const WordAwareArabicText({
    super.key,
    required this.ayah,
    required this.surahNumber,
    required this.fontSize,
    required this.lineHeight,
    required this.isActive,
  });

  @override
  ConsumerState<WordAwareArabicText> createState() => _WordAwareArabicTextState();
}

class _WordAwareArabicTextState extends ConsumerState<WordAwareArabicText> {
  late List<String> _words;
  late int _prefix;
  List<TapGestureRecognizer> _recognizers = [];

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(covariant WordAwareArabicText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ayah.arabicText != widget.ayah.arabicText ||
        oldWidget.surahNumber != widget.surahNumber ||
        oldWidget.ayah.numberInSurah != widget.ayah.numberInSurah) {
      _prepare();
    }
  }

  void _prepare() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _words = splitArabicWords(widget.ayah.arabicText);
    _prefix = bismillahPrefixWordCount(
      _words,
      surahNumber: widget.surahNumber,
      ayahNumber: widget.ayah.numberInSurah,
    );
    _recognizers = List.generate(_words.length, (i) => TapGestureRecognizer()..onTap = () => _onWordTap(i));
  }

  @override
  void dispose() {
    for (final r in _recognizers) {
      r.dispose();
    }
    super.dispose();
  }

  ({int surah, int ayah, int position}) _audioAddress(int index) {
    // The Bismillah words belong to Al-Fatiha 1:1 in the word recordings.
    if (index < _prefix) return (surah: 1, ayah: 1, position: index + 1);
    return (surah: widget.surahNumber, ayah: widget.ayah.numberInSurah, position: index - _prefix + 1);
  }

  void _onWordTap(int index) {
    final a = _audioAddress(index);
    ref.read(wordAudioProvider.notifier).play(surahNumber: a.surah, ayahNumber: a.ayah, wordPosition: a.position);
  }

  @override
  Widget build(BuildContext context) {
    final highlightEnabled = ref.watch(wordHighlightEnabledProvider);

    int? recitedIndex;
    if (widget.isActive && highlightEnabled) {
      recitedIndex = ref.watch(
        audioPlayerControllerProvider.select(
          (s) => estimateWordIndex(words: _words, position: s.position, duration: s.duration, firstWord: _prefix),
        ),
      );
    }

    final tappedKey = ref.watch(wordAudioProvider.select((s) => s.activeKey));

    final base = AppTextStyles.arabicAyah(fontSize: widget.fontSize, height: widget.lineHeight);
    final highlight = base.copyWith(
      color: AppColors.accentGold,
      backgroundColor: AppColors.accentGold.withValues(alpha: 0.18),
    );

    final spans = <InlineSpan>[];
    for (var i = 0; i < _words.length; i++) {
      final a = _audioAddress(i);
      final isTapped = tappedKey == '${a.surah}:${a.ayah}:${a.position}';
      final highlighted = isTapped || recitedIndex == i;
      spans.add(
        TextSpan(
          text: i == _words.length - 1 ? _words[i] : '${_words[i]} ',
          style: highlighted ? highlight : base,
          recognizer: _recognizers[i],
        ),
      );
    }

    return Text.rich(
      TextSpan(children: spans, style: base),
      textAlign: TextAlign.right,
      textDirection: TextDirection.rtl,
    );
  }
}
