import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../../hadith/data/hadith_di.dart';
import '../../../hadith/domain/entities/hadith.dart';
import '../../../hadith/presentation/providers/hadith_providers.dart';
import '../../data/datasources/library_local_datasource.dart';
import '../../data/library_di.dart';
import '../../domain/entities/recent_activity_entry.dart';

class RecentActivityNotifier extends Notifier<List<RecentActivityEntry>> {
  @override
  List<RecentActivityEntry> build() => ref.watch(libraryLocalDataSourceProvider).getActivity();

  Future<void> log(RecentActivityEntry entry) async {
    await ref.read(libraryLocalDataSourceProvider).logActivity(entry);
    state = ref.read(libraryLocalDataSourceProvider).getActivity();
  }

  Future<void> clear() async {
    await ref.read(libraryLocalDataSourceProvider).clearActivity();
    state = const [];
  }
}

final recentActivityProvider =
    NotifierProvider<RecentActivityNotifier, List<RecentActivityEntry>>(RecentActivityNotifier.new);

class LibraryStorageUsage {
  final int hadithBytes;
  final int quranBytes;

  const LibraryStorageUsage({required this.hadithBytes, required this.quranBytes});

  int get totalBytes => hadithBytes + quranBytes;

  double get hadithFraction => totalBytes == 0 ? 0 : hadithBytes / totalBytes;
}

final libraryStorageUsageProvider = Provider<LibraryStorageUsage>((ref) {
  final hadithBytes = LibraryLocalDataSource.boxFileSizeBytes(ref.watch(hadithCacheBoxProvider));
  final quranBytes = LibraryLocalDataSource.boxFileSizeBytes(ref.watch(surahCacheBoxProvider));
  return LibraryStorageUsage(hadithBytes: hadithBytes, quranBytes: quranBytes);
});

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) return '${kb.toStringAsFixed(0)} KB';
  final mb = kb / 1024;
  if (mb < 1024) return '${mb.toStringAsFixed(1)} MB';
  return '${(mb / 1024).toStringAsFixed(2)} GB';
}

typedef FavoriteHadithEntry = ({String collectionId, int hadithNumber, Hadith? hadith, DateTime savedAt});

final favoriteHadithEntriesProvider = FutureProvider<List<FavoriteHadithEntry>>((ref) async {
  final raw = ref.watch(hadithLocalDataSourceProvider).getFavorites();
  final result = <FavoriteHadithEntry>[];
  for (final entry in raw) {
    final collectionId = entry['collectionId'] as String;
    final hadithNumber = entry['hadithNumber'] as int;
    final savedAt = DateTime.tryParse(entry['savedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0);
    Hadith? hadith;
    try {
      hadith = await ref.read(hadithByIdProvider((collectionId: collectionId, hadithNumber: hadithNumber)).future);
    } catch (_) {
      hadith = null;
    }
    result.add((collectionId: collectionId, hadithNumber: hadithNumber, hadith: hadith, savedAt: savedAt));
  }
  result.sort((a, b) => b.savedAt.compareTo(a.savedAt));
  return result;
});

const String favoritesCollectionId = 'preset_favorites';

typedef HadithNoteEntry = ({String collectionId, int hadithNumber, String note});

final hadithNoteEntriesProvider = Provider<List<HadithNoteEntry>>((ref) {
  final raw = ref.watch(hadithLocalDataSourceProvider).getAllNotes();
  return [
    for (final entry in raw)
      (
        collectionId: entry['collectionId'] as String,
        hadithNumber: entry['hadithNumber'] as int,
        note: entry['note'] as String,
      ),
  ];
});
