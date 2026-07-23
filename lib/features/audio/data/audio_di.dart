import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repositories/audio_repository.dart';
import '../domain/usecases/get_reciters.dart';
import 'audio_repository_impl.dart';

final audioRepositoryProvider = Provider<AudioRepository>((ref) => const AudioRepositoryImpl());

final getRecitersProvider = Provider((ref) => GetReciters(ref.watch(audioRepositoryProvider)));
