import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_button.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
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
      backgroundColor: Colors.transparent,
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
    final theme = Theme.of(context);
    final isEditing = widget.existing != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppRadius.xl),
            topRight: Radius.circular(AppRadius.xl),
          ),
        ),
        padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                margin: const EdgeInsets.only(bottom: AppSpacing.lg),
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.sticky_note_2_outlined, size: 18, color: AppColors.primary),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isEditing ? 'Edit Note' : 'New Note',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '${widget.surahNameEnglish} : ${widget.ayahNumberInSurah}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHigh,
                borderRadius: AppRadius.mdRadius,
              ),
              child: TextField(
                controller: _controller,
                autofocus: true,
                maxLines: 5,
                minLines: 3,
                style: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
                decoration: const InputDecoration(
                  hintText: 'Write your reflection…',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(AppSpacing.md),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            PremiumButton(
              label: 'Save Note',
              onPressed: _save,
              icon: Icons.check_rounded,
              expand: true,
            ),
          ],
        ),
      ),
    );
  }
}
