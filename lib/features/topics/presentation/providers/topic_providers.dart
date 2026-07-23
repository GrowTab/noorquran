import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/topic_di.dart';
import '../../domain/entities/topic.dart';

final topicsProvider = Provider<List<Topic>>((ref) => ref.watch(getTopicsProvider).call());

final topicByIdProvider = Provider.family<Topic?, String>((ref, id) => ref.watch(getTopicByIdProvider).call(id));

final topicSearchQueryProvider = StateProvider<String>((ref) => '');

final filteredTopicsProvider = Provider<List<Topic>>((ref) {
  final query = ref.watch(topicSearchQueryProvider).trim().toLowerCase();
  final topics = ref.watch(topicsProvider);
  if (query.isEmpty) return topics;
  return topics.where((t) => t.name.toLowerCase().contains(query) || t.description.toLowerCase().contains(query)).toList();
});
