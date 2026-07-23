import 'package:flutter/material.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/surah.dart';

/// Full-width card for a Surah in the browse list: number badge, Arabic +
/// English names, revelation type, Ayah count, and a favorite toggle.
class SurahListTile extends StatelessWidget {
  final Surah surah;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const SurahListTile({
    super.key,
    required this.surah,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  '${surah.number}',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(surah.nameEnglish, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${surah.nameTranslation} · ${surah.revelationType} · ${surah.numberOfAyahs} Ayahs',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12, color: theme.colorScheme.outline),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(surah.nameArabic, style: AppTextStyles.arabicAyah(fontSize: 22, height: 1)),
              IconButton(
                onPressed: onToggleFavorite,
                icon: Icon(
                  surah.isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: surah.isFavorite ? theme.colorScheme.error : theme.colorScheme.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
