import 'package:equatable/equatable.dart';

typedef DownloadProgressCallback = void Function({
  required int completed,
  required int total,
  required int downloadedBytes,
  required int totalBytes,
  required String currentSurahName,
});

class DownloadStatus extends Equatable {
  final bool isDownloading;
  final int completedSurahs;
  final int totalSurahs;
  final bool isComplete;
  final String? downloadedTranslationEdition;
  final DateTime? completedAt;
  final int downloadedBytes;
  final int totalBytes;
  final String? currentSurahName;
  final bool isWaitingForNetwork;

  const DownloadStatus({
    this.isDownloading = false,
    this.completedSurahs = 0,
    this.totalSurahs = 114,
    this.isComplete = false,
    this.downloadedTranslationEdition,
    this.completedAt,
    this.downloadedBytes = 0,
    this.totalBytes = 0,
    this.currentSurahName,
    this.isWaitingForNetwork = false,
  });

  double get progress => totalSurahs == 0 ? 0 : completedSurahs / totalSurahs;

  int get remainingBytes => (totalBytes - downloadedBytes).clamp(0, totalBytes);

  DownloadStatus copyWith({
    bool? isDownloading,
    int? completedSurahs,
    int? totalSurahs,
    bool? isComplete,
    String? downloadedTranslationEdition,
    DateTime? completedAt,
    int? downloadedBytes,
    int? totalBytes,
    String? currentSurahName,
    bool? isWaitingForNetwork,
  }) =>
      DownloadStatus(
        isDownloading: isDownloading ?? this.isDownloading,
        completedSurahs: completedSurahs ?? this.completedSurahs,
        totalSurahs: totalSurahs ?? this.totalSurahs,
        isComplete: isComplete ?? this.isComplete,
        downloadedTranslationEdition: downloadedTranslationEdition ?? this.downloadedTranslationEdition,
        completedAt: completedAt ?? this.completedAt,
        downloadedBytes: downloadedBytes ?? this.downloadedBytes,
        totalBytes: totalBytes ?? this.totalBytes,
        currentSurahName: currentSurahName ?? this.currentSurahName,
        isWaitingForNetwork: isWaitingForNetwork ?? this.isWaitingForNetwork,
      );

  @override
  List<Object?> get props => [
        isDownloading,
        completedSurahs,
        totalSurahs,
        isComplete,
        downloadedTranslationEdition,
        completedAt,
        downloadedBytes,
        totalBytes,
        currentSurahName,
        isWaitingForNetwork,
      ];
}
