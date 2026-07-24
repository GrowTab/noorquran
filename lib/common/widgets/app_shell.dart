import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../features/audio/presentation/widgets/mini_player.dart';
import '../../features/voice_navigation/presentation/widgets/mic_fab.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  // branchIndex refers to the StatefulShellBranch order in app_router.dart
  // (Home, Quran, Search, Bookmarks, Library, Settings) — Search and Bookmarks
  // are reachable but intentionally omitted from the bottom nav.
  static const _destinations = [
    (branchIndex: 0, icon: Icons.home_rounded, outline: Icons.home_outlined, label: 'Home'),
    (branchIndex: 1, icon: Icons.auto_stories_rounded, outline: Icons.auto_stories_outlined, label: 'Quran'),
    (branchIndex: 4, icon: Icons.local_library_rounded, outline: Icons.local_library_outlined, label: 'Library'),
    (branchIndex: 5, icon: Icons.tune_rounded, outline: Icons.tune_outlined, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final systemNavBarInset = MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      floatingActionButton: const MicFab(),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg + systemNavBarInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const MiniPlayer(),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: Container(
                  height: 64,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface.withValues(alpha: isDark ? 0.7 : 0.85),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(color: theme.colorScheme.onSurface.withValues(alpha: 0.06)),
                  ),
                  child: Row(
                    children: [
                      for (final dest in _destinations)
                        Expanded(
                          child: _NavItem(
                            entry: dest,
                            selected: navigationShell.currentIndex == dest.branchIndex,
                            onTap: () => navigationShell.goBranch(dest.branchIndex, initialLocation: dest.branchIndex == navigationShell.currentIndex),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final ({int branchIndex, IconData icon, IconData outline, String label}) entry;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({required this.entry, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = selected ? AppColors.accentGold : theme.colorScheme.onSurface.withValues(alpha: 0.55);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: AnimatedDefaultTextStyle(
        duration: const Duration(milliseconds: 200),
        style: theme.textTheme.labelSmall!.copyWith(color: color, fontWeight: selected ? FontWeight.w700 : FontWeight.w500),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(selected ? entry.icon : entry.outline, key: ValueKey(selected), color: color, size: 24),
            ),
            const SizedBox(height: 3),
            Text(entry.label),
          ],
        ),
      ),
    );
  }
}
