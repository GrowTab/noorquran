import 'package:flutter/material.dart';

import '../../domain/entities/collection.dart';

/// A single collection tile in the Collections grid.
class CollectionCard extends StatelessWidget {
  final Collection collection;
  final VoidCallback onTap;

  const CollectionCard({super.key, required this.collection, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                collection.isPreset ? Icons.folder_special_outlined : Icons.folder_outlined,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(collection.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('${collection.ayahs.length} Ayahs', style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
