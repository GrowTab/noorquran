import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/azkar_item.dart';
import '../../domain/entities/custom_wird_item.dart';
import '../../domain/entities/divine_name.dart';
import '../../domain/entities/tasbih_session.dart';
import '../../domain/repositories/islamic_tools_repository.dart';
import '../constants/azkar_data.dart';
import '../constants/divine_names_data.dart';
import '../datasources/islamic_tools_local_datasource.dart';

class IslamicToolsRepositoryImpl implements IslamicToolsRepository {
  final IslamicToolsLocalDataSource localDataSource;

  const IslamicToolsRepositoryImpl(this.localDataSource);

  @override
  List<DivineName> getDivineNames() => kDivineNames;

  @override
  List<AzkarItem> getAzkar(AzkarCategory category) =>
      kAzkarData.where((a) => a.category == category).toList();

  @override
  Set<int> getFavoriteDivineNameNumbers() => localDataSource.getFavoriteDivineNameNumbers();

  @override
  Future<Either<Failure, Unit>> toggleFavoriteDivineName(int number) async {
    try {
      final current = localDataSource.getFavoriteDivineNameNumbers();
      if (!current.add(number)) current.remove(number);
      await localDataSource.saveFavoriteDivineNameNumbers(current);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to update favorites.'));
    }
  }

  @override
  TasbihSession getTasbihSession() => localDataSource.getTasbihSession();

  @override
  Future<Either<Failure, Unit>> saveTasbihSession(TasbihSession session) async {
    try {
      await localDataSource.saveTasbihSession(session);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to save the Tasbih counter.'));
    }
  }

  @override
  List<CustomWirdItem> getCustomWirdItems() => localDataSource.getCustomWirdItems();

  @override
  Future<Either<Failure, Unit>> saveCustomWirdItems(List<CustomWirdItem> items) async {
    try {
      await localDataSource.saveCustomWirdItems(items);
      return const Right(unit);
    } catch (_) {
      return const Left(CacheFailure('Failed to save the custom wird item.'));
    }
  }
}
