import '../../domain/entities/hadith_book.dart';

class HadithBookModel extends HadithBook {
  const HadithBookModel({
    required super.collectionId,
    required super.bookNumber,
    required super.name,
    required super.hadithCount,
  });

  factory HadithBookModel.fromCacheJson(Map<String, dynamic> json) => HadithBookModel(
        collectionId: json['collectionId'] as String,
        bookNumber: json['bookNumber'] as int,
        name: json['name'] as String,
        hadithCount: json['hadithCount'] as int,
      );

  Map<String, dynamic> toCacheJson() => {
        'collectionId': collectionId,
        'bookNumber': bookNumber,
        'name': name,
        'hadithCount': hadithCount,
      };
}
