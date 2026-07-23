import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../providers/islamic_tools_providers.dart';

/// Grid of the 99 Names of Allah (Asma-ul-Husna), favoritable.
class DivineNamesScreen extends ConsumerWidget {
  const DivineNamesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = ref.watch(divineNamesProvider);
    final favorites = ref.watch(favoriteDivineNamesProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('99 Names of Allah')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.95,
        ),
        itemCount: names.length,
        itemBuilder: (context, index) {
          final name = names[index];
          final isFavorite = favorites.contains(name.number);
          return Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => ref.read(favoriteDivineNamesProvider.notifier).toggle(name.number),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('${name.number}', style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline)),
                        Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          size: 16,
                          color: isFavorite ? theme.colorScheme.error : theme.colorScheme.outline,
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(name.arabic, style: AppTextStyles.arabicAyah(fontSize: 26, height: 1.2), textAlign: TextAlign.center),
                    const SizedBox(height: 8),
                    Text(
                      name.transliteration,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      name.meaning,
                      style: theme.textTheme.bodySmall,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
