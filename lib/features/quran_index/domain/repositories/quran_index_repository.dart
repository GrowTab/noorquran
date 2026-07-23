import '../entities/index_entry.dart';

/// The Quran Index is bundled static reference data — no network, no
/// persistence.
abstract class QuranIndexRepository {
  List<IndexEntry> getEntries();

  List<IndexEntry> getEntriesByCategory(QuranIndexCategory category);

  IndexEntry? getEntryById(String id);
}
