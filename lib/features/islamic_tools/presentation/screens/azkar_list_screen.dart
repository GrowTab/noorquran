import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/azkar_item.dart';
import '../providers/islamic_tools_providers.dart';

/// List of Azkar/Duas for one category (Morning, Evening, or Daily Duas),
/// with a per-item tap-to-complete counter for the current session.
class AzkarListScreen extends ConsumerStatefulWidget {
  final AzkarCategory category;

  const AzkarListScreen({super.key, required this.category});

  @override
  ConsumerState<AzkarListScreen> createState() => _AzkarListScreenState();
}

class _AzkarListScreenState extends ConsumerState<AzkarListScreen> {
  final Map<String, int> _completedCounts = {};

  @override
  Widget build(BuildContext context) {
    final items = ref.watch(azkarProvider(widget.category));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(widget.category.label)),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final completed = _completedCounts[item.id] ?? 0;
          final isDone = completed >= item.repeatCount;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.arabicText,
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: AppTextStyles.arabicAyah(fontSize: 22),
                  ),
                  const SizedBox(height: 8),
                  Text(item.transliteration, style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic)),
                  const SizedBox(height: 8),
                  Text(item.translation, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Text(item.reference, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.outline)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('$completed / ${item.repeatCount}', style: theme.textTheme.labelLarge),
                      FilledButton.icon(
                        onPressed: isDone
                            ? null
                            : () => setState(() => _completedCounts[item.id] = completed + 1),
                        icon: Icon(isDone ? Icons.check_circle : Icons.add_circle_outline),
                        label: Text(isDone ? 'Done' : 'Recite'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
