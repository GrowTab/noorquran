import '../entities/root_word.dart';
import '../repositories/root_word_repository.dart';

class GetRootWordById {
  final RootWordRepository repository;

  const GetRootWordById(this.repository);

  RootWord? call(String id) => repository.getRootWordById(id);
}
