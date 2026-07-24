import 'package:equatable/equatable.dart';

enum RecentActivityType { bookmarked, favorited, collectionCreated, hifzStarted, noteCreated, downloaded }

class RecentActivityEntry extends Equatable {
  final RecentActivityType type;
  final String title;
  final String subtitle;
  final DateTime timestamp;

  const RecentActivityEntry({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timestamp,
  });

  factory RecentActivityEntry.fromMap(Map<dynamic, dynamic> map) => RecentActivityEntry(
        type: RecentActivityType.values.byName(map['type'] as String),
        title: map['title'] as String,
        subtitle: map['subtitle'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
      );

  Map<String, dynamic> toMap() => {
        'type': type.name,
        'title': title,
        'subtitle': subtitle,
        'timestamp': timestamp.toIso8601String(),
      };

  @override
  List<Object?> get props => [type, title, subtitle, timestamp];
}
