import '../entities/hadith_collection.dart';
import '../repositories/hadith_repository.dart';

class GetCollections {
  final HadithRepository repository;

  const GetCollections(this.repository);

  List<HadithCollection> call() => repository.getAvailableCollections();
}
