import 'package:equatable/equatable.dart';

class TasbihHistoryEntry extends Equatable {
  final String phraseId;
  final String title;
  final int count;
  final int target;
  final DateTime completedAt;

  const TasbihHistoryEntry({
    required this.phraseId,
    required this.title,
    required this.count,
    required this.target,
    required this.completedAt,
  });

  @override
  List<Object?> get props => [phraseId, title, count, target, completedAt];
}

class TasbihSession extends Equatable {
  final String phraseId;
  final String title;
  final String arabicText;
  final String meaning;
  final int count;
  final int target;
  final bool vibrateEnabled;
  final List<TasbihHistoryEntry> history;

  const TasbihSession({
    this.phraseId = 'subhanallah',
    this.title = 'SubhanAllah',
    this.arabicText = 'سُبْحَانَ اللَّهِ',
    this.meaning = 'Glory be to Allah',
    this.count = 0,
    this.target = 33,
    this.vibrateEnabled = true,
    this.history = const [],
  });

  TasbihSession copyWith({
    String? phraseId,
    String? title,
    String? arabicText,
    String? meaning,
    int? count,
    int? target,
    bool? vibrateEnabled,
    List<TasbihHistoryEntry>? history,
  }) =>
      TasbihSession(
        phraseId: phraseId ?? this.phraseId,
        title: title ?? this.title,
        arabicText: arabicText ?? this.arabicText,
        meaning: meaning ?? this.meaning,
        count: count ?? this.count,
        target: target ?? this.target,
        vibrateEnabled: vibrateEnabled ?? this.vibrateEnabled,
        history: history ?? this.history,
      );

  int get dailyTotal {
    final now = DateTime.now();
    return history
        .where((e) => e.completedAt.year == now.year && e.completedAt.month == now.month && e.completedAt.day == now.day)
        .fold(0, (sum, e) => sum + e.count);
  }

  int get streakDays {
    if (history.isEmpty) return 0;
    final days = history.map((e) => DateTime(e.completedAt.year, e.completedAt.month, e.completedAt.day)).toSet();
    var streak = 0;
    var cursor = DateTime.now();
    cursor = DateTime(cursor.year, cursor.month, cursor.day);
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  @override
  List<Object?> get props => [phraseId, title, arabicText, meaning, count, target, vibrateEnabled, history];
}
