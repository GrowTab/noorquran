import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../prayer_times/presentation/providers/prayer_location_providers.dart';
import '../../../prayer_times/presentation/providers/prayer_times_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../settings/presentation/widgets/profile_avatar_picker.dart';

class HomeTopBar extends ConsumerWidget {
  final VoidCallback? onSearch;
  final VoidCallback? onNotifications;

  const HomeTopBar({
    super.key,
    this.onSearch,
    this.onNotifications,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final location = ref.watch(prayerLocationNotifierProvider).valueOrNull?.displayName;
    final hijriDate = ref.watch(todayTimingsProvider).valueOrNull?.hijriDate;
    final hijriLabel = hijriDate == null ? null : '${hijriDate.monthNameEn} ${hijriDate.year}';
    final subtitle = [?location, ?hijriLabel].join(' • ');
    final profileImagePath = ref.watch(settingsNotifierProvider).profileImagePath;

    return Row(
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => showProfilePicturePicker(context, ref),
          child: ProfileAvatar(imagePath: profileImagePath, size: 36),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Noor Al-Quran', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              if (subtitle.isNotEmpty)
                Text(subtitle, style: theme.textTheme.labelSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
        IconButton(
          onPressed: onSearch,
          icon: Icon(Icons.search_rounded, color: theme.colorScheme.onSurface),
        ),
        IconButton(
          onPressed: onNotifications,
          icon: Icon(Icons.notifications_none_rounded, color: theme.colorScheme.onSurface),
        ),
      ],
    ).animate().fadeIn(duration: 250.ms);
  }
}

class HomeGreetingHeader extends ConsumerWidget {
  const HomeGreetingHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final name = ref.watch(settingsNotifierProvider).userName;
    final displayName = name.isEmpty ? '' : ', $name';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Assalamu Alaikum$displayName',
          style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'May your day be filled with divine light.',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontStyle: FontStyle.italic,
            color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
          ),
        ),
      ],
    ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.1, end: 0);
  }
}
