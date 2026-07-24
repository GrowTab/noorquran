import '../../domain/entities/hadith.dart';

class HadithModel extends Hadith {
  const HadithModel({
    required super.collectionId,
    required super.hadithNumber,
    required super.bookNumber,
    required super.bookName,
    required super.chapterNumber,
    required super.chapterName,
    required super.arabicText,
    required super.translationText,
    required super.referenceNumber,
    super.grade,
    super.narrator,
  });

  factory HadithModel.fromCacheJson(Map<String, dynamic> json) => HadithModel(
        collectionId: json['collectionId'] as String,
        hadithNumber: json['hadithNumber'] as int,
        bookNumber: json['bookNumber'] as int,
        bookName: json['bookName'] as String,
        chapterNumber: json['chapterNumber'] as int,
        chapterName: json['chapterName'] as String,
        arabicText: json['arabicText'] as String,
        translationText: json['translationText'] as String,
        referenceNumber: json['referenceNumber'] as String,
        grade: json['grade'] as String?,
        narrator: json['narrator'] as String?,
      );

  Map<String, dynamic> toCacheJson() => {
        'collectionId': collectionId,
        'hadithNumber': hadithNumber,
        'bookNumber': bookNumber,
        'bookName': bookName,
        'chapterNumber': chapterNumber,
        'chapterName': chapterName,
        'arabicText': arabicText,
        'translationText': translationText,
        'referenceNumber': referenceNumber,
        'grade': grade,
        'narrator': narrator,
      };
}
