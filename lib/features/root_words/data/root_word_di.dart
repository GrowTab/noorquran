import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/repositories/root_word_repository.dart';
import '../domain/usecases/get_root_word_by_id.dart';
import '../domain/usecases/get_root_words.dart';
import 'repositories/root_word_repository_impl.dart';

final rootWordRepositoryProvider = Provider<RootWordRepository>((ref) => const RootWordRepositoryImpl());

final getRootWordsProvider = Provider((ref) => GetRootWords(ref.watch(rootWordRepositoryProvider)));
final getRootWordByIdProvider = Provider((ref) => GetRootWordById(ref.watch(rootWordRepositoryProvider)));
