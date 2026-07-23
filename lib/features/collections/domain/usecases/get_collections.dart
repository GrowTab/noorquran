import '../entities/collection.dart';
import '../repositories/collection_repository.dart';

class GetCollections {
  final CollectionRepository repository;

  const GetCollections(this.repository);

  List<Collection> call() => repository.getCollections();
}
