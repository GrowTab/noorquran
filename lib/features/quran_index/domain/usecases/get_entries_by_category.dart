import '../entities/index_entry.dart';
import '../repositories/quran_index_repository.dart';

class GetEntriesByCategory {
  final QuranIndexRepository repository;

  const GetEntriesByCategory(this.repository);

  List<IndexEntry> call(QuranIndexCategory category) => repository.getEntriesByCategory(category);
}
