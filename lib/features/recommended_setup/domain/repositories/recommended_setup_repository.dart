import '../entities/recommended_setup_preferences.dart';

abstract class RecommendedSetupRepository {
  RecommendedSetupPreferences getPreferences();
  Future<void> savePreferences(RecommendedSetupPreferences preferences);
}
