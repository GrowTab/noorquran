import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/learn_quran_di.dart';
import '../../domain/entities/practice_stats.dart';

final practiceStatsProvider = Provider<PracticeStats>((ref) => ref.watch(learnQuranRepositoryProvider).getPracticeStats());

const int kPracticeSessionXp = 5;

String practiceLessonId(String letterId) => 'practice_$letterId';
