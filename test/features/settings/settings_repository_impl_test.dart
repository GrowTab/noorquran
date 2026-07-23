import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:noor_quran/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:noor_quran/features/settings/data/models/app_settings_model.dart';
import 'package:noor_quran/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:noor_quran/features/settings/domain/entities/app_settings.dart';

class MockLocalDataSource extends Mock implements SettingsLocalDataSource {}

void main() {
  late SettingsRepositoryImpl repository;
  late MockLocalDataSource localDataSource;

  setUpAll(() => registerFallbackValue(const AppSettingsModel()));

  setUp(() {
    localDataSource = MockLocalDataSource();
    repository = SettingsRepositoryImpl(localDataSource);
  });

  test('getSettings returns whatever the local datasource has', () {
    const tSettings = AppSettingsModel(arabicFontSize: 30);
    when(() => localDataSource.getSettings()).thenReturn(tSettings);

    expect(repository.getSettings(), tSettings);
  });

  test('saveSettings converts the entity to a model before persisting', () async {
    when(() => localDataSource.saveSettings(any())).thenAnswer((_) async {});

    await repository.saveSettings(const AppSettings(arabicFontSize: 28));

    final captured = verify(() => localDataSource.saveSettings(captureAny())).captured.single as AppSettingsModel;
    expect(captured.arabicFontSize, 28);
  });
}
