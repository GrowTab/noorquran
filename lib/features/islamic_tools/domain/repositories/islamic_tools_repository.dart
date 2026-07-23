import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/azkar_item.dart';
import '../entities/divine_name.dart';
import '../entities/tasbih_session.dart';

/// The 99 Names and Azkar text are bundled static reference data (no
/// network needed); favorites and the Tasbih counter are the only pieces
/// persisted locally.
abstract class IslamicToolsRepository {
  List<DivineName> getDivineNames();

  List<AzkarItem> getAzkar(AzkarCategory category);

  Set<int> getFavoriteDivineNameNumbers();

  Future<Either<Failure, Unit>> toggleFavoriteDivineName(int number);

  TasbihSession getTasbihSession();

  Future<Either<Failure, Unit>> saveTasbihSession(TasbihSession session);
}
