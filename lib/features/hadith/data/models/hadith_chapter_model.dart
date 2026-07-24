import '../../domain/entities/hadith_chapter.dart';

class HadithChapterModel extends HadithChapter {
  const HadithChapterModel({
    required super.collectionId,
    required super.bookNumber,
    required super.chapterNumber,
    required super.name,
    required super.hadithCount,
  });

  factory HadithChapterModel.fromCacheJson(Map<String, dynamic> json) => HadithChapterModel(
        collectionId: json['collectionId'] as String,
        bookNumber: json['bookNumber'] as int,
        chapterNumber: json['chapterNumber'] as int,
        name: json['name'] as String,
        hadithCount: json['hadithCount'] as int,
      );

  Map<String, dynamic> toCacheJson() => {
        'collectionId': collectionId,
        'bookNumber': bookNumber,
        'chapterNumber': chapterNumber,
        'name': name,
        'hadithCount': hadithCount,
      };
}
