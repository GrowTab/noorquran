import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_providers.dart';

/// Shown once, the first time the user reaches Home with no saved name, so
/// the app can greet them by name and show it across the app immediately.
Future<void> showNameSetupDialog(BuildContext context, WidgetRef ref) async {
  final controller = TextEditingController();

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Welcome!'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('What should we call you?'),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Your name', border: OutlineInputBorder()),
            onSubmitted: (_) => _save(dialogContext, ref, controller.text),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            ref.read(settingsNotifierProvider.notifier).markNameSetupPromptShown();
            Navigator.pop(dialogContext);
          },
          child: const Text('Skip'),
        ),
        FilledButton(
          onPressed: () => _save(dialogContext, ref, controller.text),
          child: const Text('Save'),
        ),
      ],
    ),
  );

  controller.dispose();
}

void _save(BuildContext dialogContext, WidgetRef ref, String name) {
  final trimmed = name.trim();
  if (trimmed.isNotEmpty) {
    ref.read(settingsNotifierProvider.notifier).setUserName(trimmed);
  }
  ref.read(settingsNotifierProvider.notifier).markNameSetupPromptShown();
  Navigator.pop(dialogContext);
}
