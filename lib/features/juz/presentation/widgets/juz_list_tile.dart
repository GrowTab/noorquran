import 'package:flutter/material.dart';

import '../../domain/entities/juz_summary.dart';

/// Card for a single Juz: number badge plus its start/end Surah:Ayah range.
class JuzListTile extends StatelessWidget {
  final JuzSummary juz;
  final VoidCallback onTap;

  const JuzListTile({super.key, required this.juz, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Text(
                  '${juz.number}',
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.onPrimaryContainer, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Juz ${juz.number}', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      '${juz.startSurahName} ${juz.startAyahNumber} — ${juz.endSurahName} ${juz.endAyahNumber}',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12, color: theme.colorScheme.outline),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}
