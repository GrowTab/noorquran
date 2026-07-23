import '../entities/topic.dart';
import '../repositories/topic_repository.dart';

class GetTopicById {
  final TopicRepository repository;

  const GetTopicById(this.repository);

  Topic? call(String id) => repository.getTopicById(id);
}
