import '../entities/index_entry.dart';
import '../repositories/quran_index_repository.dart';

class GetIndexEntries {
  final QuranIndexRepository repository;

  const GetIndexEntries(this.repository);

  List<IndexEntry> call() => repository.getEntries();
}
