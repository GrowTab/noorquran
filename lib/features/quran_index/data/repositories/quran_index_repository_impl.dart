import '../../domain/entities/index_entry.dart';
import '../../domain/repositories/quran_index_repository.dart';
import '../constants/quran_index_data.dart';

class QuranIndexRepositoryImpl implements QuranIndexRepository {
  const QuranIndexRepositoryImpl();

  @override
  List<IndexEntry> getEntries() => kQuranIndexData;

  @override
  List<IndexEntry> getEntriesByCategory(QuranIndexCategory category) =>
      kQuranIndexData.where((e) => e.category == category).toList();

  @override
  IndexEntry? getEntryById(String id) {
    for (final entry in kQuranIndexData) {
      if (entry.id == id) return entry;
    }
    return null;
  }
}
