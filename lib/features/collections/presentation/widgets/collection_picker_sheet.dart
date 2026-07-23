import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/collection.dart';
import '../providers/collection_providers.dart';

/// Bottom sheet to choose which Collection an Ayah should be added to, or
/// create a new one on the fly.
class CollectionPickerSheet extends ConsumerWidget {
  final CollectionAyah ayah;

  const CollectionPickerSheet({super.key, required this.ayah});

  static Future<void> show(BuildContext context, {required CollectionAyah ayah}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => CollectionPickerSheet(ayah: ayah),
    );
  }

  Future<void> _createAndAdd(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('New Collection'),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'Name')),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(controller.text.trim()), child: const Text('Create')),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    final notifier = ref.read(collectionsNotifierProvider.notifier);
    await notifier.create(name);
    final created = ref.read(collectionsNotifierProvider).firstWhere((c) => c.name == name);
    await notifier.addAyah(created.id, ayah);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final collections = ref.watch(collectionsNotifierProvider);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Add to Collection', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final collection in collections)
                  ListTile(
                    leading: Icon(collection.isPreset ? Icons.folder_special_outlined : Icons.folder_outlined),
                    title: Text(collection.name),
                    trailing: collection.ayahs.any((a) => a.globalAyahNumber == ayah.globalAyahNumber)
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () async {
                      await ref.read(collectionsNotifierProvider.notifier).addAyah(collection.id, ayah);
                      if (context.mounted) Navigator.of(context).pop();
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.add),
                  title: const Text('New Collection'),
                  onTap: () => _createAndAdd(context, ref),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
