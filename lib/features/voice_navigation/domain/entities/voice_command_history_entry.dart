import 'package:equatable/equatable.dart';

import 'voice_command.dart';

/// A previously executed command, persisted so the overlay can show
/// "recent" and "most used" commands and (over time) surface better
/// suggestions.
class VoiceCommandHistoryEntry extends Equatable {
  final String rawText;
  final VoiceCommandType type;
  final DateTime lastUsedAt;
  final int useCount;
  final bool isFavorite;

  const VoiceCommandHistoryEntry({
    required this.rawText,
    required this.type,
    required this.lastUsedAt,
    this.useCount = 1,
    this.isFavorite = false,
  });

  VoiceCommandHistoryEntry copyWith({DateTime? lastUsedAt, int? useCount, bool? isFavorite}) =>
      VoiceCommandHistoryEntry(
        rawText: rawText,
        type: type,
        lastUsedAt: lastUsedAt ?? this.lastUsedAt,
        useCount: useCount ?? this.useCount,
        isFavorite: isFavorite ?? this.isFavorite,
      );

  @override
  List<Object?> get props => [rawText, type, lastUsedAt, useCount, isFavorite];
}
