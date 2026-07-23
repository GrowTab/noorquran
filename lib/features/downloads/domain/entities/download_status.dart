import 'package:equatable/equatable.dart';

/// Progress/result of downloading the entire Quran (Arabic text + one
/// translation edition) for offline use.
class DownloadStatus extends Equatable {
  final bool isDownloading;
  final int completedSurahs;
  final int totalSurahs;
  final bool isComplete;
  final String? downloadedTranslationEdition;
  final DateTime? completedAt;

  const DownloadStatus({
    this.isDownloading = false,
    this.completedSurahs = 0,
    this.totalSurahs = 114,
    this.isComplete = false,
    this.downloadedTranslationEdition,
    this.completedAt,
  });

  double get progress => totalSurahs == 0 ? 0 : completedSurahs / totalSurahs;

  DownloadStatus copyWith({
    bool? isDownloading,
    int? completedSurahs,
    int? totalSurahs,
    bool? isComplete,
    String? downloadedTranslationEdition,
    DateTime? completedAt,
  }) =>
      DownloadStatus(
        isDownloading: isDownloading ?? this.isDownloading,
        completedSurahs: completedSurahs ?? this.completedSurahs,
        totalSurahs: totalSurahs ?? this.totalSurahs,
        isComplete: isComplete ?? this.isComplete,
        downloadedTranslationEdition: downloadedTranslationEdition ?? this.downloadedTranslationEdition,
        completedAt: completedAt ?? this.completedAt,
      );

  @override
  List<Object?> get props =>
      [isDownloading, completedSurahs, totalSurahs, isComplete, downloadedTranslationEdition, completedAt];
}
