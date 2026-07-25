import 'package:hive/hive.dart';

import '../../domain/entities/download_status.dart';

abstract class DownloadsLocalDataSource {
  DownloadStatus getStatus();
  Future<void> saveStatus(DownloadStatus status);
  Future<void> clearStatus();
}

class DownloadsLocalDataSourceImpl implements DownloadsLocalDataSource {
  static const String _key = 'download_status';

  final Box downloadsBox;

  const DownloadsLocalDataSourceImpl(this.downloadsBox);

  @override
  DownloadStatus getStatus() {
    final raw = downloadsBox.get(_key) as Map<dynamic, dynamic>?;
    if (raw == null) return const DownloadStatus();

    return DownloadStatus(
      isComplete: raw['isComplete'] as bool? ?? false,
      completedSurahs: raw['completedSurahs'] as int? ?? 0,
      totalSurahs: raw['totalSurahs'] as int? ?? 114,
      downloadedTranslationEdition: raw['downloadedTranslationEdition'] as String?,
      completedAt: raw['completedAt'] == null ? null : DateTime.parse(raw['completedAt'] as String),
      downloadedBytes: raw['downloadedBytes'] as int? ?? 0,
      totalBytes: raw['totalBytes'] as int? ?? 0,
      currentSurahName: raw['currentSurahName'] as String?,
    );
  }

  @override
  Future<void> saveStatus(DownloadStatus status) async {
    await downloadsBox.put(_key, {
      'isComplete': status.isComplete,
      'completedSurahs': status.completedSurahs,
      'totalSurahs': status.totalSurahs,
      'downloadedTranslationEdition': status.downloadedTranslationEdition,
      'completedAt': status.completedAt?.toIso8601String(),
      'downloadedBytes': status.downloadedBytes,
      'totalBytes': status.totalBytes,
      'currentSurahName': status.currentSurahName,
    });
  }

  @override
  Future<void> clearStatus() async {
    await downloadsBox.delete(_key);
  }
}
