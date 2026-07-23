import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/topics/data/constants/topics_data.dart';
import 'package:noor_quran/features/topics/data/repositories/topic_repository_impl.dart';

void main() {
  const repository = TopicRepositoryImpl();

  test('getTopics returns every bundled topic', () {
    expect(repository.getTopics(), same(kTopicsData));
  });

  test('topic ids are unique', () {
    final ids = kTopicsData.map((t) => t.id).toSet();
    expect(ids.length, kTopicsData.length);
  });

  test('every topic has at least one verse reference', () {
    for (final topic in kTopicsData) {
      expect(topic.verses, isNotEmpty, reason: topic.id);
    }
  });

  test('getTopicById finds an existing topic', () {
    final topic = repository.getTopicById('patience');
    expect(topic, isNotNull);
    expect(topic!.name, 'Patience');
  });

  test('getTopicById returns null for an unknown id', () {
    expect(repository.getTopicById('nonexistent'), isNull);
  });
}
