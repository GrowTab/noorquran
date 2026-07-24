import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/downloads_di.dart';
import '../../domain/entities/download_status.dart';

class DownloadsNotifier extends Notifier<DownloadStatus> {
  @override
  DownloadStatus build() => ref.watch(downloadsRepositoryProvider).getStatus();

  /// Returns an error message on failure, or `null` on success, so callers
  /// can surface it (e.g. a SnackBar) without this notifier depending on UI.
  Future<String?> startDownload(String translationEdition) async {
    state = state.copyWith(isDownloading: true, completedSurahs: 0);

    final result = await ref.read(downloadEntireQuranProvider).call(
          translationEdition: translationEdition,
          onProgress: (completed, total) {
            state = state.copyWith(isDownloading: true, completedSurahs: completed, totalSurahs: total);
          },
        );

    return result.fold(
      (failure) {
        state = state.copyWith(isDownloading: false);
        return failure.message;
      },
      (_) {
        state = DownloadStatus(
          isComplete: true,
          completedSurahs: 114,
          totalSurahs: 114,
          downloadedTranslationEdition: translationEdition,
          completedAt: DateTime.now(),
        );
        return null;
      },
    );
  }

  Future<void> clearDownloads() async {
    await ref.read(clearDownloadsProvider).call();
    state = const DownloadStatus();
  }
}

final downloadsNotifierProvider = NotifierProvider<DownloadsNotifier, DownloadStatus>(DownloadsNotifier.new);
