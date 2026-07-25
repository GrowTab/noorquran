import 'package:equatable/equatable.dart';

class CustomWirdItem extends Equatable {
  final String id;
  final String title;
  final String arabicText;
  final String meaning;
  final int surahNumber;
  final int? ayahNumber;
  final int defaultTarget;

  const CustomWirdItem({
    required this.id,
    required this.title,
    required this.arabicText,
    required this.meaning,
    required this.surahNumber,
    this.ayahNumber,
    this.defaultTarget = 33,
  });

  @override
  List<Object?> get props => [id, title, arabicText, meaning, surahNumber, ayahNumber, defaultTarget];
}
