import '../entities/topic.dart';
import '../repositories/topic_repository.dart';

class GetTopics {
  final TopicRepository repository;

  const GetTopics(this.repository);

  List<Topic> call() => repository.getTopics();
}
