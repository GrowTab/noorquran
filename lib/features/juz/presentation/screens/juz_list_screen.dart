import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/error_retry_view.dart';
import '../../../../common/widgets/shimmer_box.dart';
import '../../../../core/router/app_router.dart';
import '../providers/juz_providers.dart';
import '../widgets/juz_list_tile.dart';

/// Browse all 30 Juz; tapping one opens its full Ayah reader.
class JuzListScreen extends ConsumerWidget {
  const JuzListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final juz = ref.watch(allJuzProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Juz')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: juz.when(
          data: (list) => ListView.builder(
            itemCount: list.length,
            itemBuilder: (context, index) {
              final j = list[index];
              return JuzListTile(juz: j, onTap: () => context.pushJuz(j.number));
            },
          ),
          loading: () => ListView.builder(
            itemCount: 10,
            itemBuilder: (context, index) => const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: ShimmerBox(height: 78),
            ),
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
