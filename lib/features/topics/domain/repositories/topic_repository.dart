import '../entities/topic.dart';

/// Topics are bundled static reference data — no network, no persistence.
abstract class TopicRepository {
  List<Topic> getTopics();

  Topic? getTopicById(String id);
}
