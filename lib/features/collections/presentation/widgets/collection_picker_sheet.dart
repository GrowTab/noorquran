import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/collection.dart';
import '../providers/collection_providers.dart';

class CollectionPickerSheet extends ConsumerWidget {
  final CollectionAyah ayah;

  const CollectionPickerSheet({super.key, required this.ayah});

  static Future<void> show(BuildContext context, {required CollectionAyah ayah}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CollectionPickerSheet(ayah: ayah),
    );
  }

  Future<void> _createAndAdd(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppRadius.lgRadius),
        title: const Text('New Collection'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Name'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(controller.text.trim()), child: const Text('Create')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    final notifier = ref.read(collectionsNotifierProvider.notifier);
    await notifier.create(name);
    // Use the most recent match so duplicate names resolve to the new one,
    // and bail out cleanly if creation failed.
    final created = ref.read(collectionsNotifierProvider).lastWhereOrNull((c) => c.name == name);
    if (created == null) return;
    await notifier.addAyah(created.id, ayah);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final collections = ref.watch(collectionsNotifierProvider);

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: AppRadius.xlRadius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.12),
              blurRadius: 24,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.xl, AppSpacing.lg, AppSpacing.xl, AppSpacing.sm),
              child: Row(
                children: [
                  Text('Add to Collection', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                children: [
                  for (final collection in collections)
                    ListTile(
                      shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
                      leading: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: collection.isPreset
                              ? AppColors.accentGold.withValues(alpha: isDark ? 0.16 : 0.12)
                              : AppColors.primary.withValues(alpha: isDark ? 0.16 : 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          collection.isPreset ? Icons.folder_special_outlined : Icons.folder_outlined,
                          size: 18,
                          color: collection.isPreset ? AppColors.accentGold : AppColors.primary,
                        ),
                      ),
                      title: Text(collection.name, style: theme.textTheme.bodyLarge),
                      trailing: collection.ayahs.any((a) => a.globalAyahNumber == ayah.globalAyahNumber)
                          ? Icon(Icons.check_circle, color: AppColors.success)
                          : null,
                      onTap: () async {
                        await ref.read(collectionsNotifierProvider.notifier).addAyah(collection.id, ayah);
                        if (context.mounted) Navigator.of(context).pop();
                      },
                    ),
                  ListTile(
                    shape: RoundedRectangleBorder(borderRadius: AppRadius.mdRadius),
                    leading: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.06),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.add, size: 18, color: theme.colorScheme.onSurface.withValues(alpha: 0.7)),
                    ),
                    title: const Text('New Collection'),
                    onTap: () => _createAndAdd(context, ref),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
