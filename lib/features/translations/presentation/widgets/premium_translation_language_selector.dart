import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/translation_edition.dart';

/// A premium, glassmorphic pill that shows the currently selected
/// translation language and opens an animated bottom sheet to switch it.
/// Switching is instant — [onChanged] fires immediately so callers can
/// update playback reactively without restarting anything.
class PremiumTranslationLanguageSelector extends StatelessWidget {
  final String selectedIdentifier;
  final List<TranslationEdition> editions;
  final ValueChanged<String> onChanged;

  const PremiumTranslationLanguageSelector({
    super.key,
    required this.selectedIdentifier,
    required this.onChanged,
    this.editions = kAvailableTranslations,
  });

  TranslationEdition get _selected =>
      editions.firstWhere((e) => e.identifier == selectedIdentifier, orElse: () => editions.first);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = _selected;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        splashColor: AppColors.accentGold.withValues(alpha: 0.2),
        onTap: () => _openPicker(context),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
            border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.15)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(selected.flagEmoji, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: AppSpacing.xs),
              Flexible(
                child: Text(
                  selected.language,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.expand_more_rounded, size: 18, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }

  void _openPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _LanguageSheet(
        editions: editions,
        selectedIdentifier: selectedIdentifier,
        onSelected: (identifier) {
          Navigator.of(sheetContext).pop();
          if (identifier != selectedIdentifier) onChanged(identifier);
        },
      ),
    );
  }
}

class _LanguageSheet extends StatelessWidget {
  final List<TranslationEdition> editions;
  final String selectedIdentifier;
  final ValueChanged<String> onSelected;

  const _LanguageSheet({required this.editions, required this.selectedIdentifier, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return SafeArea(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        builder: (context, t, child) => Transform.translate(
          offset: Offset(0, (1 - t) * 24),
          child: Opacity(opacity: t, child: child),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(28),
                  color: (isDark ? AppColors.surfaceDark : AppColors.surfaceLight).withValues(alpha: 0.85),
                  border: Border.all(color: theme.colorScheme.outline.withValues(alpha: 0.12)),
                ),
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: AppSpacing.md),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                    Text(
                      'Translation Language',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    for (final edition in editions)
                      _LanguageTile(
                        edition: edition,
                        selected: edition.identifier == selectedIdentifier,
                        onTap: () => onSelected(edition.identifier),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final TranslationEdition edition;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageTile({required this.edition, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Material(
        color: selected ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          splashColor: AppColors.accentGold.withValues(alpha: 0.2),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
            child: Row(
              children: [
                Text(edition.flagEmoji, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        edition.language,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: selected ? AppColors.primary : theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        edition.name,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 150),
                  child: selected
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.accentGold, key: ValueKey('sel'))
                      : const SizedBox(width: 24, key: ValueKey('unsel')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
