import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_providers.dart';

Future<void> showNameSetupDialog(BuildContext context, WidgetRef ref) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => _NameSetupDialogContent(ref: ref),
  );
}

class _NameSetupDialogContent extends StatefulWidget {
  const _NameSetupDialogContent({required this.ref});

  final WidgetRef ref;

  @override
  State<_NameSetupDialogContent> createState() => _NameSetupDialogContentState();
}

class _NameSetupDialogContentState extends State<_NameSetupDialogContent> {
  // Owned by this State so Flutter only disposes it once the dialog's exit
  // transition has actually finished unmounting the TextField — disposing
  // it manually right after showDialog() resolves races the fade-out
  // animation and disposes it while the field is still on screen.
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save(String name) {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) {
      widget.ref.read(settingsNotifierProvider.notifier).setUserName(trimmed);
    }
    widget.ref.read(settingsNotifierProvider.notifier).markNameSetupPromptShown();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Welcome!'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('What should we call you?'),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Your name', border: OutlineInputBorder()),
            onSubmitted: _save,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () {
            widget.ref.read(settingsNotifierProvider.notifier).markNameSetupPromptShown();
            Navigator.pop(context);
          },
          child: const Text('Skip'),
        ),
        FilledButton(
          onPressed: () => _save(_controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
