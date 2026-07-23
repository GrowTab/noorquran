import '../../domain/entities/topic.dart';
import '../../domain/repositories/topic_repository.dart';
import '../constants/topics_data.dart';

class TopicRepositoryImpl implements TopicRepository {
  const TopicRepositoryImpl();

  @override
  List<Topic> getTopics() => kTopicsData;

  @override
  Topic? getTopicById(String id) {
    for (final topic in kTopicsData) {
      if (topic.id == id) return topic;
    }
    return null;
  }
}
