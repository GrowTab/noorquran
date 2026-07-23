import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/islamic_tools_providers.dart';

const List<String> _kCommonDhikr = ['SubhanAllah', 'Alhamdulillah', 'Allahu Akbar', 'La ilaha illallah', 'Astaghfirullah'];

/// Digital Tasbih (dhikr) counter with a configurable target.
class TasbihCounterScreen extends ConsumerWidget {
  const TasbihCounterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(tasbihSessionProvider);
    final notifier = ref.read(tasbihSessionProvider.notifier);
    final theme = Theme.of(context);
    final reachedTarget = session.count >= session.target && session.target > 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasbih Counter'),
        actions: [
          IconButton(tooltip: 'Reset', icon: const Icon(Icons.refresh), onPressed: notifier.reset),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                for (final dhikr in _kCommonDhikr)
                  ChoiceChip(
                    label: Text(dhikr),
                    selected: session.dhikrText == dhikr,
                    onSelected: (_) => notifier.setDhikrText(dhikr),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text(session.dhikrText, style: theme.textTheme.titleLarge),
            const SizedBox(height: 24),
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: notifier.increment,
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: reachedTarget ? Colors.green : theme.colorScheme.primaryContainer,
                    ),
                    child: Center(
                      child: Text(
                        '${session.count}',
                        style: theme.textTheme.displayLarge?.copyWith(
                          color: reachedTarget ? Colors.white : theme.colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Text('Target: ${session.target}', style: theme.textTheme.bodyMedium),
            Slider(
              value: session.target.toDouble(),
              min: 1,
              max: 100,
              divisions: 99,
              label: '${session.target}',
              onChanged: (value) => notifier.setTarget(value.round()),
            ),
            const SizedBox(height: 8),
            const Text('Tap the circle to count', style: TextStyle(fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }
}
