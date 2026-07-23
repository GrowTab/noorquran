import '../../domain/entities/reading_progress.dart';

class ReadingProgressModel extends ReadingProgress {
  const ReadingProgressModel({
    super.readAyahNumbers,
    super.dailyLog,
    super.dailyGoal,
  });

  factory ReadingProgressModel.fromJson(Map<String, dynamic> json) => ReadingProgressModel(
        readAyahNumbers: (json['readAyahNumbers'] as List<dynamic>? ?? []).cast<int>(),
        dailyLog: (json['dailyLog'] as Map? ?? {}).map(
          (key, value) => MapEntry(key as String, (value as List<dynamic>).cast<int>()),
        ),
        dailyGoal: json['dailyGoal'] as int? ?? 10,
      );

  factory ReadingProgressModel.fromEntity(ReadingProgress progress) => ReadingProgressModel(
        readAyahNumbers: progress.readAyahNumbers,
        dailyLog: progress.dailyLog,
        dailyGoal: progress.dailyGoal,
      );

  Map<String, dynamic> toJson() => {
        'readAyahNumbers': readAyahNumbers,
        'dailyLog': dailyLog,
        'dailyGoal': dailyGoal,
      };
}
