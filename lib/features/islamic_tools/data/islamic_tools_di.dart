import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/di/core_providers.dart';
import '../domain/repositories/islamic_tools_repository.dart';
import '../domain/usecases/get_azkar.dart';
import '../domain/usecases/get_custom_wird_items.dart';
import '../domain/usecases/get_divine_names.dart';
import '../domain/usecases/get_tasbih_session.dart';
import '../domain/usecases/save_custom_wird_items.dart';
import '../domain/usecases/save_tasbih_session.dart';
import '../domain/usecases/toggle_favorite_divine_name.dart';
import 'datasources/islamic_tools_local_datasource.dart';
import 'repositories/islamic_tools_repository_impl.dart';

final islamicToolsLocalDataSourceProvider = Provider<IslamicToolsLocalDataSource>((ref) {
  return IslamicToolsLocalDataSourceImpl(ref.watch(islamicToolsBoxProvider));
});

final islamicToolsRepositoryProvider = Provider<IslamicToolsRepository>((ref) {
  return IslamicToolsRepositoryImpl(ref.watch(islamicToolsLocalDataSourceProvider));
});

final getDivineNamesProvider = Provider((ref) => GetDivineNames(ref.watch(islamicToolsRepositoryProvider)));
final getAzkarProvider = Provider((ref) => GetAzkar(ref.watch(islamicToolsRepositoryProvider)));
final toggleFavoriteDivineNameProvider =
    Provider((ref) => ToggleFavoriteDivineName(ref.watch(islamicToolsRepositoryProvider)));
final getTasbihSessionProvider = Provider((ref) => GetTasbihSession(ref.watch(islamicToolsRepositoryProvider)));
final saveTasbihSessionProvider = Provider((ref) => SaveTasbihSession(ref.watch(islamicToolsRepositoryProvider)));
final getCustomWirdItemsProvider =
    Provider((ref) => GetCustomWirdItems(ref.watch(islamicToolsRepositoryProvider)));
final saveCustomWirdItemsProvider =
    Provider((ref) => SaveCustomWirdItems(ref.watch(islamicToolsRepositoryProvider)));
