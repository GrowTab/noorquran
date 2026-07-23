import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repositories/quran_index_repository.dart';
import '../domain/usecases/get_entries_by_category.dart';
import '../domain/usecases/get_index_entries.dart';
import '../domain/usecases/get_index_entry_by_id.dart';
import 'repositories/quran_index_repository_impl.dart';

final quranIndexRepositoryProvider = Provider<QuranIndexRepository>((ref) => const QuranIndexRepositoryImpl());

final getIndexEntriesProvider = Provider((ref) => GetIndexEntries(ref.watch(quranIndexRepositoryProvider)));
final getEntriesByCategoryProvider = Provider((ref) => GetEntriesByCategory(ref.watch(quranIndexRepositoryProvider)));
final getIndexEntryByIdProvider = Provider((ref) => GetIndexEntryById(ref.watch(quranIndexRepositoryProvider)));
