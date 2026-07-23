import 'package:flutter/material.dart';

import '../../../../core/router/app_router.dart';

/// Hub for the Islamic Tools: 99 Names, Tasbih Counter, Morning/Evening
/// Azkar, and Daily Duas.
class IslamicToolsHubScreen extends StatelessWidget {
  const IslamicToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tiles = <(IconData, String, String, VoidCallback)>[
      (Icons.auto_awesome_outlined, '99 Names of Allah', 'Asma-ul-Husna', () => context.pushDivineNames()),
      (Icons.fingerprint, 'Tasbih Counter', 'Digital dhikr counter', () => context.pushTasbih()),
      (Icons.wb_sunny_outlined, 'Morning Azkar', 'Start your day right', () => context.pushAzkar('morning')),
      (Icons.nights_stay_outlined, 'Evening Azkar', 'End your day right', () => context.pushAzkar('evening')),
      (Icons.volunteer_activism_outlined, 'Daily Duas', 'Supplications for daily life', () => context.pushAzkar('dailyDua')),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Islamic Tools')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: tiles.length,
        itemBuilder: (context, index) {
          final (icon, title, subtitle, onTap) = tiles[index];
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: theme.colorScheme.primaryContainer,
                child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
              ),
              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text(subtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: onTap,
            ),
          );
        },
      ),
    );
  }
}
