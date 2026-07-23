import 'package:equatable/equatable.dart';

enum AzkarCategory { morning, evening, dailyDua }

extension AzkarCategoryLabel on AzkarCategory {
  String get label => switch (this) {
        AzkarCategory.morning => 'Morning Azkar',
        AzkarCategory.evening => 'Evening Azkar',
        AzkarCategory.dailyDua => 'Daily Duas',
      };
}

/// A single Dhikr / Dua entry: Arabic text, transliteration, translation,
/// how many times it's recited, and (for Duas) its source reference.
class AzkarItem extends Equatable {
  final String id;
  final AzkarCategory category;
  final String arabicText;
  final String transliteration;
  final String translation;
  final int repeatCount;
  final String reference;

  const AzkarItem({
    required this.id,
    required this.category,
    required this.arabicText,
    required this.transliteration,
    required this.translation,
    required this.repeatCount,
    required this.reference,
  });

  @override
  List<Object?> get props => [id, category, arabicText, transliteration, translation, repeatCount, reference];
}
