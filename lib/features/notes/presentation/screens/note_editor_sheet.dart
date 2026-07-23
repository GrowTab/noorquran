import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/note.dart';
import '../providers/note_providers.dart';

/// Bottom sheet to create or edit a Note for a given Ayah.
class NoteEditorSheet extends ConsumerStatefulWidget {
  final int globalAyahNumber;
  final int surahNumber;
  final String surahNameEnglish;
  final int ayahNumberInSurah;
  final Note? existing;

  const NoteEditorSheet({
    super.key,
    required this.globalAyahNumber,
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.ayahNumberInSurah,
    this.existing,
  });

  static Future<void> show(
    BuildContext context, {
    required int globalAyahNumber,
    required int surahNumber,
    required String surahNameEnglish,
    required int ayahNumberInSurah,
    Note? existing,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => NoteEditorSheet(
        globalAyahNumber: globalAyahNumber,
        surahNumber: surahNumber,
        surahNameEnglish: surahNameEnglish,
        ayahNumberInSurah: ayahNumberInSurah,
        existing: existing,
      ),
    );
  }

  @override
  ConsumerState<NoteEditorSheet> createState() => _NoteEditorSheetState();
}

class _NoteEditorSheetState extends ConsumerState<NoteEditorSheet> {
  late final TextEditingController _controller = TextEditingController(text: widget.existing?.content ?? '');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final content = _controller.text.trim();
    if (content.isEmpty) return;
    final now = DateTime.now();
    if (widget.existing != null) {
      ref.read(notesNotifierProvider.notifier).update(widget.existing!.copyWith(content: content, updatedAt: now));
    } else {
      ref.read(notesNotifierProvider.notifier).add(
            Note(
              id: now.microsecondsSinceEpoch.toString(),
              globalAyahNumber: widget.globalAyahNumber,
              surahNumber: widget.surahNumber,
              surahNameEnglish: widget.surahNameEnglish,
              ayahNumberInSurah: widget.ayahNumberInSurah,
              content: content,
              createdAt: now,
              updatedAt: now,
            ),
          );
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${widget.surahNameEnglish} : ${widget.ayahNumberInSurah}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            maxLines: 5,
            decoration: const InputDecoration(hintText: 'Write your note…', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(onPressed: _save, child: const Text('Save Note')),
          ),
        ],
      ),
    );
  }
}
