import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../providers/topic_providers.dart';

/// Every verse reference curated under one Topic; tapping opens that Ayah's
/// Surah in the Reader.
class TopicDetailScreen extends ConsumerWidget {
  final String topicId;

  const TopicDetailScreen({super.key, required this.topicId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topic = ref.watch(topicByIdProvider(topicId));

    if (topic == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Topic not found.')));
    }

    return Scaffold(
      appBar: AppBar(title: Text(topic.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(topic.description, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 16),
          for (final ref_ in topic.verses)
            Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: Text('${ref_.surahNameEnglish} : ${ref_.ayahNumberInSurah}'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.pushSurah(ref_.surahNumber),
              ),
            ),
        ],
      ),
    );
  }
}
