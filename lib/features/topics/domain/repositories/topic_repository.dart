import '../entities/topic.dart';

abstract class TopicRepository {
  List<Topic> getTopics();

  Topic? getTopicById(String id);
}
