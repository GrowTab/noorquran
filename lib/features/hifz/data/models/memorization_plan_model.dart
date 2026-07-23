import '../../domain/entities/memorization_plan.dart';

class MemorizationPlanModel extends MemorizationPlan {
  const MemorizationPlanModel({
    required super.id,
    required super.surahNumber,
    required super.surahNameEnglish,
    required super.startAyah,
    required super.endAyah,
    required super.dailyTargetAyahs,
    required super.createdAt,
  });

  factory MemorizationPlanModel.fromJson(Map<String, dynamic> json) => MemorizationPlanModel(
        id: json['id'] as String,
        surahNumber: json['surahNumber'] as int,
        surahNameEnglish: json['surahNameEnglish'] as String,
        startAyah: json['startAyah'] as int,
        endAyah: json['endAyah'] as int,
        dailyTargetAyahs: json['dailyTargetAyahs'] as int,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );

  factory MemorizationPlanModel.fromEntity(MemorizationPlan plan) => MemorizationPlanModel(
        id: plan.id,
        surahNumber: plan.surahNumber,
        surahNameEnglish: plan.surahNameEnglish,
        startAyah: plan.startAyah,
        endAyah: plan.endAyah,
        dailyTargetAyahs: plan.dailyTargetAyahs,
        createdAt: plan.createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'surahNumber': surahNumber,
        'surahNameEnglish': surahNameEnglish,
        'startAyah': startAyah,
        'endAyah': endAyah,
        'dailyTargetAyahs': dailyTargetAyahs,
        'createdAt': createdAt.toIso8601String(),
      };
}
