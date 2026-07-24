import '../entities/index_entry.dart';

abstract class QuranIndexRepository {
  List<IndexEntry> getEntries();

  List<IndexEntry> getEntriesByCategory(QuranIndexCategory category);

  IndexEntry? getEntryById(String id);
}
