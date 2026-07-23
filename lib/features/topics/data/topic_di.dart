import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repositories/topic_repository.dart';
import '../domain/usecases/get_topic_by_id.dart';
import '../domain/usecases/get_topics.dart';
import 'repositories/topic_repository_impl.dart';

final topicRepositoryProvider = Provider<TopicRepository>((ref) => const TopicRepositoryImpl());

final getTopicsProvider = Provider((ref) => GetTopics(ref.watch(topicRepositoryProvider)));
final getTopicByIdProvider = Provider((ref) => GetTopicById(ref.watch(topicRepositoryProvider)));
