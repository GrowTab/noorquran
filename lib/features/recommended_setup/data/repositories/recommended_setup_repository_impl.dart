import '../../domain/entities/recommended_setup_preferences.dart';
import '../../domain/repositories/recommended_setup_repository.dart';
import '../datasources/recommended_setup_local_datasource.dart';

class RecommendedSetupRepositoryImpl implements RecommendedSetupRepository {
  final RecommendedSetupLocalDataSource localDataSource;

  const RecommendedSetupRepositoryImpl({required this.localDataSource});

  @override
  RecommendedSetupPreferences getPreferences() => localDataSource.getPreferences();

  @override
  Future<void> savePreferences(RecommendedSetupPreferences preferences) {
    return localDataSource.savePreferences(preferences);
  }
}
