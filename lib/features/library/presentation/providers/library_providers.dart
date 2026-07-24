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

/// Real on-disk offline storage usage: the Hadith cache box (downloaded
/// collections + reading cache) and the Quran surah cache box. There is no
/// separate downloaded-audio-file store in this app to measure, so this is
/// the true total of what's actually cached locally.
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

/// One favorited Hadith, resolved with its text for the "Your Favorites" card.
typedef FavoriteHadithEntry = ({String collectionId, int hadithNumber, Hadith? hadith});

final favoriteHadithEntriesProvider = FutureProvider<List<FavoriteHadithEntry>>((ref) async {
  final raw = ref.watch(hadithLocalDataSourceProvider).getFavorites();
  final result = <FavoriteHadithEntry>[];
  for (final entry in raw) {
    final collectionId = entry['collectionId'] as String;
    final hadithNumber = entry['hadithNumber'] as int;
    Hadith? hadith;
    try {
      hadith = await ref.read(hadithByIdProvider((collectionId: collectionId, hadithNumber: hadithNumber)).future);
    } catch (_) {
      hadith = null;
    }
    result.add((collectionId: collectionId, hadithNumber: hadithNumber, hadith: hadith));
  }
  return result;
});

const String favoritesCollectionId = 'preset_favorites';
