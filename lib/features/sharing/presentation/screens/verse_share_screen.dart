import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/utils/widget_image_capture.dart';
import '../../../achievements/presentation/providers/achievements_providers.dart';
import '../../domain/entities/share_card_options.dart';
import '../providers/share_providers.dart';
import '../widgets/verse_share_card.dart';

/// Lets the user style an Ayah as a shareable image card (background,
/// format, whether to include the translation) and export it via the
/// system share sheet or save it to the device.
class VerseShareScreen extends ConsumerStatefulWidget {
  final String arabicText;
  final String translationText;
  final String surahNameEnglish;
  final int ayahNumberInSurah;

  const VerseShareScreen({
    super.key,
    required this.arabicText,
    required this.translationText,
    required this.surahNameEnglish,
    required this.ayahNumberInSurah,
  });

  @override
  ConsumerState<VerseShareScreen> createState() => _VerseShareScreenState();
}

class _VerseShareScreenState extends ConsumerState<VerseShareScreen> {
  final _boundaryKey = GlobalKey();
  bool _isExporting = false;

  Future<File> _renderToFile() async {
    final bytes = await WidgetImageCapture.capturePng(_boundaryKey);
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/verse_${widget.surahNameEnglish}_${widget.ayahNumberInSurah}_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    return file.writeAsBytes(bytes);
  }

  Future<void> _share() async {
    setState(() => _isExporting = true);
    try {
      final file = await _renderToFile();
      await Share.shareXFiles([XFile(file.path)]);
      await ref.read(markVerseSharedActionProvider).call();
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _download() async {
    setState(() => _isExporting = true);
    try {
      final bytes = await WidgetImageCapture.capturePng(_boundaryKey);
      final dir = await getApplicationDocumentsDirectory();
      final file = File(
        '${dir.path}/verse_${widget.surahNameEnglish}_${widget.ayahNumberInSurah}_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(bytes);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Saved to ${file.path}')));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final options = ref.watch(shareCardOptionsProvider);
    final notifier = ref.read(shareCardOptionsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Share Verse')),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: RepaintBoundary(
                    key: _boundaryKey,
                    child: VerseShareCard(
                      arabicText: widget.arabicText,
                      translationText: widget.translationText,
                      surahNameEnglish: widget.surahNameEnglish,
                      ayahNumberInSurah: widget.ayahNumberInSurah,
                      options: options,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final format in ShareCardFormat.values)
                    ChoiceChip(
                      label: Text(format.label),
                      selected: options.format == format,
                      onSelected: (_) => notifier.setFormat(format),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  for (final style in ShareBackgroundStyle.values)
                    ChoiceChip(
                      label: Text(style.label),
                      selected: options.backgroundStyle == style,
                      onSelected: (_) => notifier.setBackgroundStyle(style),
                    ),
                ],
              ),
            ),
            SwitchListTile(
              title: const Text('Include translation'),
              value: options.showTranslation,
              onChanged: notifier.setShowTranslation,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isExporting ? null : _download,
                      icon: const Icon(Icons.download_outlined),
                      label: const Text('Download'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isExporting ? null : _share,
                      icon: _isExporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.share_outlined),
                      label: const Text('Share'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
