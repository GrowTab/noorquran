import 'package:hive/hive.dart';

import '../models/reading_progress_model.dart';

abstract class ReadingProgressLocalDataSource {
  ReadingProgressModel getProgress();
  Future<void> saveProgress(ReadingProgressModel progress);
}

class ReadingProgressLocalDataSourceImpl implements ReadingProgressLocalDataSource {
  static const String _key = 'reading_progress';

  final Box readingProgressBox;

  const ReadingProgressLocalDataSourceImpl(this.readingProgressBox);

  @override
  ReadingProgressModel getProgress() {
    final raw = readingProgressBox.get(_key) as Map<dynamic, dynamic>?;
    if (raw == null) return const ReadingProgressModel();
    return ReadingProgressModel.fromJson(Map<String, dynamic>.from(raw));
  }

  @override
  Future<void> saveProgress(ReadingProgressModel progress) =>
      readingProgressBox.put(_key, progress.toJson());
}
