import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../settings/presentation/providers/settings_providers.dart';
import '../../data/audio_di.dart';
import '../../domain/entities/reciter.dart';

final recitersProvider = Provider<List<Reciter>>((ref) => ref.watch(getRecitersProvider).call());

final selectedReciterProvider = StateProvider<Reciter>((ref) {
  final savedEdition = ref.watch(settingsNotifierProvider).reciterEdition;
  final reciters = ref.watch(recitersProvider);
  return reciters.firstWhere((r) => r.edition == savedEdition, orElse: () => reciters.first);
});
