import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/quran_index_di.dart';
import '../../domain/entities/index_entry.dart';

final indexEntriesProvider = Provider<List<IndexEntry>>((ref) => ref.watch(getIndexEntriesProvider).call());

final entriesByCategoryProvider = Provider.family<List<IndexEntry>, QuranIndexCategory>((ref, category) {
  return ref.watch(getEntriesByCategoryProvider).call(category);
});

final indexEntryByIdProvider = Provider.family<IndexEntry?, String>((ref, id) {
  return ref.watch(getIndexEntryByIdProvider).call(id);
});
