import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/app_skeleton.dart';
import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/premium_empty_state.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/juz_providers.dart';
import '../widgets/juz_list_tile.dart';

class JuzListScreen extends ConsumerWidget {
  const JuzListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final juz = ref.watch(allJuzProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Juz')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
        child: juz.when(
          data: (list) {
            if (list.isEmpty) {
              return const PremiumEmptyState(
                icon: Icons.menu_book_outlined,
                title: 'No Juz available',
                description: 'The Juz list could not be found.',
              );
            }
            return ListView.separated(
              itemCount: list.length,
              separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final j = list[index];
                return JuzListTile(juz: j, onTap: () => context.pushJuz(j.number))
                    .animate()
                    .fadeIn(delay: Duration(milliseconds: 25 * index), duration: 250.ms)
                    .slideY(begin: 0.05, end: 0, curve: Curves.easeOut);
              },
            );
          },
          loading: () => ListView.separated(
            itemCount: 10,
            separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) => const AppSkeleton(height: 78),
          ),
          error: (error, stack) => ErrorRetryView(
            message: 'Could not load the Juz list.',
            onRetry: () => ref.invalidate(allJuzProvider),
          ),
        ),
      ),
    );
  }
}
