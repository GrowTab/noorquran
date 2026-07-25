import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../entities/azkar_item.dart';
import '../entities/custom_wird_item.dart';
import '../entities/divine_name.dart';
import '../entities/tasbih_session.dart';

abstract class IslamicToolsRepository {
  List<DivineName> getDivineNames();

  List<AzkarItem> getAzkar(AzkarCategory category);

  Set<int> getFavoriteDivineNameNumbers();

  Future<Either<Failure, Unit>> toggleFavoriteDivineName(int number);

  TasbihSession getTasbihSession();

  Future<Either<Failure, Unit>> saveTasbihSession(TasbihSession session);

  List<CustomWirdItem> getCustomWirdItems();

  Future<Either<Failure, Unit>> saveCustomWirdItems(List<CustomWirdItem> items);
}
