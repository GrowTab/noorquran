import 'package:hive/hive.dart';

import '../../domain/entities/tasbih_session.dart';

abstract class IslamicToolsLocalDataSource {
  Set<int> getFavoriteDivineNameNumbers();
  Future<void> saveFavoriteDivineNameNumbers(Set<int> numbers);

  TasbihSession getTasbihSession();
  Future<void> saveTasbihSession(TasbihSession session);
}

class IslamicToolsLocalDataSourceImpl implements IslamicToolsLocalDataSource {
  static const String _favoritesKey = 'favorite_divine_names';
  static const String _tasbihKey = 'tasbih_session';

  final Box islamicToolsBox;

  const IslamicToolsLocalDataSourceImpl(this.islamicToolsBox);

  @override
  Set<int> getFavoriteDivineNameNumbers() {
    final raw = islamicToolsBox.get(_favoritesKey) as List<dynamic>?;
    if (raw == null) return {};
    return raw.cast<int>().toSet();
  }

  @override
  Future<void> saveFavoriteDivineNameNumbers(Set<int> numbers) =>
      islamicToolsBox.put(_favoritesKey, numbers.toList());

  @override
  TasbihSession getTasbihSession() {
    final raw = islamicToolsBox.get(_tasbihKey) as Map<dynamic, dynamic>?;
    if (raw == null) return const TasbihSession();
    return TasbihSession(
      dhikrText: raw['dhikrText'] as String? ?? 'SubhanAllah',
      count: raw['count'] as int? ?? 0,
      target: raw['target'] as int? ?? 33,
    );
  }

  @override
  Future<void> saveTasbihSession(TasbihSession session) => islamicToolsBox.put(_tasbihKey, {
        'dhikrText': session.dhikrText,
        'count': session.count,
        'target': session.target,
      });
}
