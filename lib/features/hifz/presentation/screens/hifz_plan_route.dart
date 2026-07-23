import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/hifz_providers.dart';
import 'hifz_practice_screen.dart';

/// Resolves a Plan id (from the route) to a [MemorizationPlan] before
/// handing off to [HifzPracticeScreen], which needs the full plan.
class HifzPlanRoute extends ConsumerWidget {
  final String planId;

  const HifzPlanRoute({super.key, required this.planId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(memorizationPlansProvider);
    final plan = plans.firstWhereOrNull((p) => p.id == planId);

    if (plan == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Plan not found.')));
    }
    return HifzPracticeScreen(plan: plan);
  }
}
