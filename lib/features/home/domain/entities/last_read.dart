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
  final bool isPaused;

  const LastRead({
    required this.surahNumber,
    required this.surahNameArabic,
    required this.surahNameEnglish,
    required this.ayahNumber,
    required this.page,
    required this.updatedAt,
    this.isPaused = false,
  });

  LastRead copyWith({
    int? surahNumber,
    String? surahNameArabic,
    String? surahNameEnglish,
    int? ayahNumber,
    int? page,
    DateTime? updatedAt,
    bool? isPaused,
  }) =>
      LastRead(
        surahNumber: surahNumber ?? this.surahNumber,
        surahNameArabic: surahNameArabic ?? this.surahNameArabic,
        surahNameEnglish: surahNameEnglish ?? this.surahNameEnglish,
        ayahNumber: ayahNumber ?? this.ayahNumber,
        page: page ?? this.page,
        updatedAt: updatedAt ?? this.updatedAt,
        isPaused: isPaused ?? this.isPaused,
      );

  factory LastRead.fromMap(Map<dynamic, dynamic> map) => LastRead(
        surahNumber: map['surahNumber'] as int,
        surahNameArabic: map['surahNameArabic'] as String,
        surahNameEnglish: map['surahNameEnglish'] as String,
        ayahNumber: map['ayahNumber'] as int,
        page: map['page'] as int,
        updatedAt: DateTime.parse(map['updatedAt'] as String),
        isPaused: map['isPaused'] as bool? ?? false,
      );

  Map<String, dynamic> toMap() => {
        'surahNumber': surahNumber,
        'surahNameArabic': surahNameArabic,
        'surahNameEnglish': surahNameEnglish,
        'ayahNumber': ayahNumber,
        'page': page,
        'updatedAt': updatedAt.toIso8601String(),
        'isPaused': isPaused,
      };

  @override
  List<Object?> get props =>
      [surahNumber, surahNameArabic, surahNameEnglish, ayahNumber, page, updatedAt, isPaused];
}
