import 'package:flutter/material.dart';

/// Instant-filter search bar for the Surah list (name, translation, number).
class SurahSearchBar extends StatelessWidget {
  final ValueChanged<String> onChanged;

  const SurahSearchBar({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SearchBar(
      hintText: 'Search Surah by name or number',
      leading: const Icon(Icons.search),
      onChanged: onChanged,
      elevation: const WidgetStatePropertyAll(0),
      backgroundColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surfaceContainerHigh),
    );
  }
}
