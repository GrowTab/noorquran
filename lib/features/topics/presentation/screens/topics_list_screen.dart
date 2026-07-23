import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../providers/topic_providers.dart';

/// Browsable list of Islamic Topics (Patience, Prayer, Mercy, ...), each
/// linking to a curated set of verses.
class TopicsListScreen extends ConsumerWidget {
  const TopicsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topics = ref.watch(filteredTopicsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Topic Explorer')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (value) => ref.read(topicSearchQueryProvider.notifier).state = value,
              decoration: const InputDecoration(
                hintText: 'Search topics…',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: topics.length,
              itemBuilder: (context, index) {
                final topic = topics[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(topic.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(topic.description),
                    trailing: Text('${topic.verses.length} verses', style: theme.textTheme.bodySmall),
                    onTap: () => context.pushTopic(topic.id),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
