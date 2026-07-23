import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/router/app_router.dart';
import '../providers/hifz_providers.dart';
import '../widgets/plan_card.dart';
import 'create_plan_sheet.dart';

/// Hifz (memorization) dashboard: active plans with progress, a due-for-
/// review count, and a difficult-verses count.
class HifzDashboardScreen extends ConsumerWidget {
  const HifzDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plans = ref.watch(memorizationPlansProvider);
    final due = ref.watch(dueForReviewProvider);
    final difficult = ref.watch(difficultAyahsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hifz'),
        actions: [
          IconButton(
            tooltip: 'New Plan',
            icon: const Icon(Icons.add),
            onPressed: () => CreatePlanSheet.show(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Card(
                  color: theme.colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.replay_circle_filled_outlined, color: theme.colorScheme.onPrimaryContainer),
                        const SizedBox(height: 8),
                        Text('${due.length}', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                        Text('Due for Review', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.priority_high),
                        const SizedBox(height: 8),
                        Text('${difficult.length}', style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
                        Text('Difficult Verses', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Plans', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if (plans.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('No memorization plans yet. Tap + to create one.'),
            )
          else
            for (final plan in plans)
              Consumer(
                builder: (context, ref, _) {
                  final progress = ref.watch(planProgressProvider(plan));
                  return PlanCard(
                    plan: plan,
                    progress: progress,
                    onTap: () => context.pushHifzPlan(plan.id),
                  );
                },
              ),
        ],
      ),
    );
  }
}
