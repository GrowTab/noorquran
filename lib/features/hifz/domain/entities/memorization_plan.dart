import 'package:equatable/equatable.dart';

class MemorizationPlan extends Equatable {
  final String id;
  final int surahNumber;
  final String surahNameEnglish;
  final int startAyah;
  final int endAyah;
  final int dailyTargetAyahs;
  final DateTime createdAt;

  const MemorizationPlan({
    required this.id,
    required this.surahNumber,
    required this.surahNameEnglish,
    required this.startAyah,
    required this.endAyah,
    required this.dailyTargetAyahs,
    required this.createdAt,
  });

  int get totalAyahs => endAyah - startAyah + 1;

  @override
  List<Object?> get props => [id, surahNumber, surahNameEnglish, startAyah, endAyah, dailyTargetAyahs, createdAt];
}
