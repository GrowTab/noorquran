import 'package:equatable/equatable.dart';

/// Tracks the user's most recent reading position for the "Continue Reading"
/// card. Persisted locally (Hive) — there is no server-side sync since the
/// API is read-only.
class LastRead extends Equatable {
  final int surahNumber;
  final String surahNameArabic;
  final String surahNameEnglish;
  final int ayahNumber;
  final int page;
  final DateTime updatedAt;

  const LastRead({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.ayahNumber,
    required this.page,
    required this.updatedAt,
  });

  factory LastRead.fromMap(Map<dynamic, dynamic> map) => LastRead(
        surahNumber: map['surahNumber'] as int,
        surahNameArabic: map['surahNameArabic'] as String,
        surahNameEnglish: map['surahNameEnglish'] as String,
        ayahNumber: map['ayahNumber'] as int,
        page: map['page'] as int,
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );

  Map<String, dynamic> toMap() => {
        'surahNumber': surahNumber,
        'surahNameArabic': surahNameArabic,
        'surahNameEnglish': surahNameEnglish,
        'ayahNumber': ayahNumber,
        'page': page,
        'updatedAt': updatedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [surahNumber, surahNameArabic, surahNameEnglish, ayahNumber, page, updatedAt];
}
