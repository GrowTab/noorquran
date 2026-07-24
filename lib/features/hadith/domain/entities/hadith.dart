import 'package:equatable/equatable.dart';

/// A single hadith, combining the Arabic-edition and translation-edition
/// payloads for the same `hadithNumber` within a collection.
class Hadith extends Equatable {
  final String collectionId;
  final int hadithNumber;
  final int bookNumber;
  final String bookName;
  final int chapterNumber;
  final String chapterName;
  final String arabicText;
  final String translationText;
  final String referenceNumber;
  final String? grade;
  final String? narrator;

  const Hadith({
    required this.collectionId,
    required this.hadithNumber,
    required this.bookNumber,
    required this.bookName,
    required this.chapterNumber,
    required this.chapterName,
    required this.arabicText,
    required this.translationText,
    required this.referenceNumber,
    this.grade,
    this.narrator,
  });

  @override
  List<Object?> get props => [
        collectionId,
        hadithNumber,
        bookNumber,
        bookName,
        chapterNumber,
        chapterName,
        arabicText,
        translationText,
        referenceNumber,
        grade,
        narrator,
      ];
}
