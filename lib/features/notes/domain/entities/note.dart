import 'package:equatable/equatable.dart';

/// A personal note a user attaches to an Ayah.
class Note extends Equatable {
  final String id;
  final int globalAyahNumber;
  final int surahNumber;
  final String surahNameEnglish;
  final int ayahNumberInSurah;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Note({
    required this.id,
    required this.globalAyahNumber,
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.ayahNumberInSurah,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  Note copyWith({String? content, DateTime? updatedAt}) => Note(
        id: id,
        globalAyahNumber: globalAyahNumber,
        surahNumber: surahNumber,
        surahNameEnglish: surahNameEnglish,
        ayahNumberInSurah: ayahNumberInSurah,
        content: content ?? this.content,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  @override
  List<Object?> get props =>
      [id, globalAyahNumber, surahNumber, surahNameEnglish, ayahNumberInSurah, content, createdAt, updatedAt];
}
