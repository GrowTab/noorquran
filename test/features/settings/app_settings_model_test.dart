import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/settings/data/models/app_settings_model.dart';
import 'package:noor_quran/features/settings/domain/entities/app_theme_mode.dart';

void main() {
  test('round-trips through JSON without losing any field', () {
    const original = AppSettingsModel(
      themeMode: AppThemeMode.dark,
      arabicFontSize: 32,
      lineHeight: 2.2,
      showTranslation: false,
      showVerseNumbers: false,
      showWordMeanings: true,
      translationEdition: 'ur.jalandhry',
      reciterEdition: 'ar.husary',
    );

    final restored = AppSettingsModel.fromJson(original.toJson());

    expect(restored, original);
  });

  test('fromJson fills in defaults for missing keys', () {
    final restored = AppSettingsModel.fromJson({});

    expect(restored, const AppSettingsModel());
  });

  test('fromJson falls back to system theme for an unrecognized value', () {
    final restored = AppSettingsModel.fromJson({'themeMode': 'not-a-real-mode'});

    expect(restored.themeMode, AppThemeMode.system);
  });
}
