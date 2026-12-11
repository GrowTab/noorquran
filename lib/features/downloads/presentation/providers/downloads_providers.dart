import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/downloads_di.dart';
import '../../domain/entities/download_status.dart';

class DownloadsNotifier extends Notifier<DownloadStatus> {
  @override
  DownloadStatus build() {
    // A saved "downloading" flag survives an app kill; without clearing it the
    // download could never be resumed because ensureQuranDownloaded() bails
    // out while isDownloading is true.
    return ref.watch(downloadsRepositoryProvider).getStatus().copyWith(isDownloading: false, isWaitingForNetwork: false);
  }

  Future<String?> startDownload(String translationEdition) async {
    state = state.copyWith(isDownloading: true, isWaitingForNetwork: false);

    final result = await ref.read(downloadEntireQuranProvider).call(
          translationEdition: translationEdition,
          onProgress: ({
            required completed,
            required total,
            required downloadedBytes,
            required totalBytes,
            required currentSurahName,
          }) {
            state = state.copyWith(
              isDownloading: true,
              isWaitingForNetwork: false,
              completedSurahs: completed,
              totalSurahs: total,
              downloadedBytes: downloadedBytes,
              totalBytes: totalBytes,
              currentSurahName: currentSurahName,
            );
          },
          onWaitingForNetwork: (waiting) {
            state = state.copyWith(isWaitingForNetwork: waiting);
          },
        );

    return result.fold(
      (failure) {
        state = state.copyWith(isDownloading: false, isWaitingForNetwork: false);
        return failure.message;
      },
      (_) {
        state = DownloadStatus(
          isComplete: true,
          completedSurahs: 114,
          totalSurahs: 114,
          downloadedTranslationEdition: translationEdition,
          completedAt: DateTime.now(),
          downloadedBytes: state.downloadedBytes,
          totalBytes: state.totalBytes,
        );
        return null;
      },
    );
  }

  /// Starts the download only if it isn't already complete or already running.
  /// Safe to call repeatedly (e.g. from onboarding) without restarting progress.
  Future<void> ensureQuranDownloaded() async {
    if (state.isComplete || state.isDownloading) return;
    final translationEdition = ref.read(settingsNotifierProvider).translationEdition;
    await startDownload(translationEdition);
  }

  Future<void> clearDownloads() async {
    await ref.read(clearDownloadsProvider).call();
    state = const DownloadStatus();
  }
}

final downloadsNotifierProvider = NotifierProvider<DownloadsNotifier, DownloadStatus>(DownloadsNotifier.new);
