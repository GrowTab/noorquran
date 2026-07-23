import 'package:flutter/material.dart';

/// A simple activity heatmap for the last 12 weeks (like a mini GitHub
/// contribution graph), one dot per day.
class ReadingCalendar extends StatelessWidget {
  final Map<String, List<int>> dailyLog;

  const ReadingCalendar({super.key, required this.dailyLog});

  static String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime.now();
    final days = List.generate(84, (i) => today.subtract(Duration(days: 83 - i)));

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: [
        for (final day in days)
          Tooltip(
            message: _dateKey(day),
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: (dailyLog[_dateKey(day)]?.isNotEmpty ?? false)
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
      ],
    );
  }
}
