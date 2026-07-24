import 'package:equatable/equatable.dart';

/// A chapter within a [HadithBook]. The `fawazahmed0/hadith-api` source
/// does not expose a distinct chapter level below its book/section
/// grouping, so each book currently surfaces as exactly one chapter that
/// mirrors it — this keeps the collection → book → chapter → hadith
/// hierarchy the app is built around honest (no fabricated subdivisions)
/// while leaving room for a real chapter level if a richer source is added
/// later.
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
