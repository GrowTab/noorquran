import 'package:equatable/equatable.dart';

/// One "book"/section within a [HadithCollection] (the CDN edition's
/// `metadata.sections` grouping), e.g. "Book of Revelation".
class HadithBook extends Equatable {
  final String collectionId;
  final int bookNumber;
  final String name;
  final int hadithCount;

  const HadithBook({
    required this.collectionId,
    required this.bookNumber,
    required this.name,
    required this.hadithCount,
  });

  @override
  List<Object?> get props => [collectionId, bookNumber, name, hadithCount];
}
