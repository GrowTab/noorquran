import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/hadith.dart';
import '../providers/hadith_providers.dart';

class HadithDetailScreen extends ConsumerWidget {
  final String collectionId;
  final int hadithNumber;

  const HadithDetailScreen({super.key, required this.collectionId, required this.hadithNumber});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hadithAsync = ref.watch(hadithByIdProvider((collectionId: collectionId, hadithNumber: hadithNumber)));

    return Scaffold(
      appBar: AppBar(title: const Text('Hadith')),
      body: hadithAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(AppSpacing.lg),
          child: Column(children: [AppSkeleton(height: 220)]),
        ),
        error: (error, _) => ErrorRetryView(
          message: 'Could not load this hadith.',
          onRetry: () => ref.invalidate(hadithByIdProvider((collectionId: collectionId, hadithNumber: hadithNumber))),
        ),
        data: (hadith) => _HadithDetailBody(hadith: hadith),
      ),
    );
  }
}

class _HadithDetailBody extends ConsumerStatefulWidget {
  final Hadith hadith;

  const _HadithDetailBody({required this.hadith});

  @override
  ConsumerState<_HadithDetailBody> createState() => _HadithDetailBodyState();
}

class _HadithDetailBodyState extends ConsumerState<_HadithDetailBody> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController();
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  ({String collectionId, int hadithNumber}) get _key =>
      (collectionId: widget.hadith.collectionId, hadithNumber: widget.hadith.hadithNumber);

  @override
  Widget build(BuildContext context) {
    final hadith = widget.hadith;
    final theme = Theme.of(context);
    final interaction = ref.watch(hadithInteractionProvider(_key));
    if (_noteController.text != (interaction.note ?? '')) {
      _noteController.text = interaction.note ?? '';
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PremiumCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hadith.arabicText.isEmpty ? 'Arabic text unavailable.' : hadith.arabicText,
                  style: AppTextStyles.arabicAyah(fontSize: 24, height: 1.9),
                  textAlign: TextAlign.right,
                  textDirection: TextDirection.rtl,
                ),
                const Divider(height: AppSpacing.xxl),
                Text(hadith.translationText, style: theme.textTheme.bodyLarge?.copyWith(height: 1.6)),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    Chip(label: Text(hadith.referenceNumber)),
                    Chip(label: Text(hadith.bookName)),
                    if (hadith.grade != null) Chip(label: Text('Grade: ${hadith.grade}')),
                    if (hadith.narrator != null) Chip(label: Text('Narrator: ${hadith.narrator}')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _ActionButton(
                icon: interaction.isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_outline_rounded,
                label: 'Bookmark',
                active: interaction.isBookmarked,
                onTap: () => ref.read(hadithInteractionProvider(_key).notifier).toggleBookmark(),
              ),
              _ActionButton(
                icon: interaction.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                label: 'Favorite',
                active: interaction.isFavorite,
                onTap: () => ref.read(hadithInteractionProvider(_key).notifier).toggleFavorite(),
              ),
              _ActionButton(
                icon: Icons.copy_rounded,
                label: 'Copy',
                onTap: () async {
                  await Clipboard.setData(ClipboardData(text: '${hadith.translationText}\n\n${hadith.referenceNumber}'));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied to clipboard')));
                  }
                },
              ),
              _ActionButton(
                icon: Icons.share_rounded,
                label: 'Share',
                onTap: () => Share.share('${hadith.translationText}\n\n${hadith.referenceNumber}'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('Note', style: theme.textTheme.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _noteController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Add a private note for this hadith…',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (value) => ref.read(hadithInteractionProvider(_key).notifier).saveNote(value),
            onTapOutside: (_) =>
                ref.read(hadithInteractionProvider(_key).notifier).saveNote(_noteController.text),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, required this.onTap, this.active = false});

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.accentGold : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Column(
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: color)),
          ],
        ),
      ),
    );
  }
}
