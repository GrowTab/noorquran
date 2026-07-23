import '../../domain/entities/memorized_ayah.dart';

class MemorizedAyahModel extends MemorizedAyah {
  const MemorizedAyahModel({
    required super.globalAyahNumber,
    required super.surahNumber,
    required super.surahNameEnglish,
    required super.ayahNumberInSurah,
    required super.memorizedAt,
    required super.nextReviewAt,
    super.isDifficult,
    super.reviewStage,
  });

  factory MemorizedAyahModel.fromJson(Map<String, dynamic> json) => MemorizedAyahModel(
        globalAyahNumber: json['globalAyahNumber'] as int,
        surahNumber: json['surahNumber'] as int,
        surahNameEnglish: json['surahNameEnglish'] as String,
        ayahNumberInSurah: json['ayahNumberInSurah'] as int,
        memorizedAt: DateTime.parse(json['memorizedAt'] as String),
        nextReviewAt: DateTime.parse(json['nextReviewAt'] as String),
        isDifficult: json['isDifficult'] as bool? ?? false,
        reviewStage: json['reviewStage'] as int? ?? 0,
      );

  factory MemorizedAyahModel.fromEntity(MemorizedAyah ayah) => MemorizedAyahModel(
        globalAyahNumber: ayah.globalAyahNumber,
        surahNumber: ayah.surahNumber,
        surahNameEnglish: ayah.surahNameEnglish,
        ayahNumberInSurah: ayah.ayahNumberInSurah,
        memorizedAt: ayah.memorizedAt,
        nextReviewAt: ayah.nextReviewAt,
        isDifficult: ayah.isDifficult,
        reviewStage: ayah.reviewStage,
      );

  Map<String, dynamic> toJson() => {
        'globalAyahNumber': globalAyahNumber,
        'surahNumber': surahNumber,
        'surahNameEnglish': surahNameEnglish,
        'ayahNumberInSurah': ayahNumberInSurah,
        'memorizedAt': memorizedAt.toIso8601String(),
        'nextReviewAt': nextReviewAt.toIso8601String(),
        'isDifficult': isDifficult,
        'reviewStage': reviewStage,
      };
}
