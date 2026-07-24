import 'package:equatable/equatable.dart';

class HadithChapter extends Equatable {
  final String collectionId;
  final int bookNumber;
  final int chapterNumber;
  final String name;
  final int hadithCount;

  const HadithChapter({
    required this.collectionId,
    required this.bookNumber,
    required this.chapterNumber,
    required this.name,
    required this.hadithCount,
  });

  @override
  List<Object?> get props => [collectionId, bookNumber, chapterNumber, name, hadithCount];
}
