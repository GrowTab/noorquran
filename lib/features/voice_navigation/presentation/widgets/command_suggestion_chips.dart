import 'package:flutter/material.dart';

class CommandSuggestionChips extends StatelessWidget {
  final List<String> suggestions;
  final ValueChanged<String> onSelected;

  const CommandSuggestionChips({super.key, required this.suggestions, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    if (suggestions.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        for (final suggestion in suggestions)
          ActionChip(
            label: Text(suggestion),
            onPressed: () => onSelected(suggestion),
          ),
      ],
    );
  }
}
