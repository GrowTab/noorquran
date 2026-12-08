import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../domain/jumuah_utils.dart';

class JumuahState {
  final Set<int> checked;
  final int durood;

  const JumuahState({this.checked = const {}, this.durood = 0});

  JumuahState copyWith({Set<int>? checked, int? durood}) =>
      JumuahState(checked: checked ?? this.checked, durood: durood ?? this.durood);
}

/// Today's Jumuah checklist and durood count, kept per calendar day.
class JumuahNotifier extends Notifier<JumuahState> {
  String get _key => 'jumuah_${dateKey(DateTime.now())}';

  @override
  JumuahState build() {
    try {
      final raw = ref.read(settingsBoxProvider).get(_key);
      if (raw is Map) {
        final list = raw['checked'];
        return JumuahState(
          checked: list is List ? list.whereType<int>().toSet() : <int>{},
          durood: raw['durood'] is int ? raw['durood'] as int : 0,
        );
      }
    } catch (_) {}
    return const JumuahState();
  }

  Future<void> _save() async {
    try {
      await ref.read(settingsBoxProvider).put(_key, {'checked': state.checked.toList(), 'durood': state.durood});
    } catch (_) {}
  }

  Future<void> toggle(int index) async {
    final next = {...state.checked};
    if (!next.remove(index)) next.add(index);
    state = state.copyWith(checked: next);
    await _save();
  }

  Future<void> addDurood([int by = 1]) async {
    state = state.copyWith(durood: (state.durood + by).clamp(0, 100000));
    await _save();
  }

  Future<void> resetDurood() async {
    state = state.copyWith(durood: 0);
    await _save();
  }
}

final jumuahProvider = NotifierProvider<JumuahNotifier, JumuahState>(JumuahNotifier.new);
