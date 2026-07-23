import '../../domain/entities/voice_command.dart';
import '../../domain/entities/voice_command_history_entry.dart';

class VoiceCommandHistoryModel extends VoiceCommandHistoryEntry {
  const VoiceCommandHistoryModel({
    required super.rawText,
    required super.type,
    required super.lastUsedAt,
    super.useCount = 1,
    super.isFavorite = false,
  });

  factory VoiceCommandHistoryModel.fromJson(Map<String, dynamic> json) => VoiceCommandHistoryModel(
        rawText: json['rawText'] as String,
        type: VoiceCommandType.values.byName(json['type'] as String),
        lastUsedAt: DateTime.parse(json['lastUsedAt'] as String),
        useCount: json['useCount'] as int? ?? 1,
        isFavorite: json['isFavorite'] as bool? ?? false,
      );

  factory VoiceCommandHistoryModel.fromEntity(VoiceCommandHistoryEntry entry) => VoiceCommandHistoryModel(
        rawText: entry.rawText,
        type: entry.type,
        lastUsedAt: entry.lastUsedAt,
        useCount: entry.useCount,
        isFavorite: entry.isFavorite,
      );

  Map<String, dynamic> toJson() => {
        'rawText': rawText,
        'type': type.name,
        'lastUsedAt': lastUsedAt.toIso8601String(),
        'useCount': useCount,
        'isFavorite': isFavorite,
      };
}
