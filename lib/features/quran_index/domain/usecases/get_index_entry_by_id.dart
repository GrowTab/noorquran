import '../entities/index_entry.dart';
import '../repositories/quran_index_repository.dart';

class GetIndexEntryById {
  final QuranIndexRepository repository;

  const GetIndexEntryById(this.repository);

  IndexEntry? call(String id) => repository.getEntryById(id);
}
