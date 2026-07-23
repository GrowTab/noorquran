import 'package:flutter/material.dart';

import '../../domain/entities/translation_edition.dart';

/// Dropdown for choosing the active translation edition, grouped by
/// language (English/Urdu/Arabic) per the spec.
class TranslationPicker extends StatelessWidget {
  final String selectedIdentifier;
  final ValueChanged<String> onChanged;

  const TranslationPicker({super.key, required this.selectedIdentifier, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: selectedIdentifier,
      decoration: const InputDecoration(border: OutlineInputBorder(), isDense: true),
      items: [
        for (final edition in kAvailableTranslations)
          DropdownMenuItem(value: edition.identifier, child: Text('${edition.language} — ${edition.name}')),
      ],
      onChanged: (value) {
        if (value != null) onChanged(value);
      },
    );
  }
}
