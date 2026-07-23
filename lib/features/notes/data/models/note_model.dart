import '../../domain/entities/note.dart';

class NoteModel extends Note {
  const NoteModel({
    required super.id,
    required super.globalAyahNumber,
    required super.surahNumber,
    required super.surahNameEnglish,
    required super.ayahNumberInSurah,
    required super.content,
    required super.createdAt,
    required super.updatedAt,
  });

  factory NoteModel.fromJson(Map<String, dynamic> json) => NoteModel(
        id: json['id'] as String,
        globalAyahNumber: json['globalAyahNumber'] as int,
        surahNumber: json['surahNumber'] as int,
        surahNameEnglish: json['surahNameEnglish'] as String,
        ayahNumberInSurah: json['ayahNumberInSurah'] as int,
        content: json['content'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );

  factory NoteModel.fromEntity(Note note) => NoteModel(
        id: note.id,
        globalAyahNumber: note.globalAyahNumber,
        surahNumber: note.surahNumber,
        surahNameEnglish: note.surahNameEnglish,
        ayahNumberInSurah: note.ayahNumberInSurah,
        content: note.content,
        createdAt: note.createdAt,
        updatedAt: note.updatedAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'globalAyahNumber': globalAyahNumber,
        'surahNumber': surahNumber,
        'surahNameEnglish': surahNameEnglish,
        'ayahNumberInSurah': ayahNumberInSurah,
        'content': content,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}
