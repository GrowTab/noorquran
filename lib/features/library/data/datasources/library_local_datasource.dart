import 'dart:io';

import 'package:hive/hive.dart';

import '../../domain/entities/recent_activity_entry.dart';

/// Persists the Library tab's activity feed. Deliberately capped so the
/// underlying Hive box (and the UI list) never grows unbounded.
class LibraryLocalDataSource {
  final Box activityBox;

  const LibraryLocalDataSource({required this.activityBox});

  static const int _maxEntries = 20;
  static const String _entriesKey = 'entries';

  List<RecentActivityEntry> getActivity() {
    final raw = activityBox.get(_entriesKey) as List<dynamic>?;
    if (raw == null) return const [];
    return raw
        .map((e) => RecentActivityEntry.fromMap(Map<dynamic, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> logActivity(RecentActivityEntry entry) async {
    final entries = [entry, ...getActivity()];
    final capped = entries.length > _maxEntries ? entries.sublist(0, _maxEntries) : entries;
    await activityBox.put(_entriesKey, capped.map((e) => e.toMap()).toList());
  }

  Future<void> clearActivity() => activityBox.delete(_entriesKey);

  /// Real on-disk size (bytes) of a Hive box's storage file, used to report
  /// genuine offline-storage usage rather than a fabricated number.
  static int boxFileSizeBytes(Box box) {
    final path = box.path;
    if (path == null) return 0;
    final file = File(path);
    return file.existsSync() ? file.lengthSync() : 0;
  }
}
