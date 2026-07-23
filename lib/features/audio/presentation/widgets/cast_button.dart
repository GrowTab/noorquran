import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../providers/audio_player_controller.dart';
import '../providers/cast_controller.dart';

/// Lets the user cast the current Surah's audio to a Chromecast device on
/// the same network. Tapping it while disconnected opens a device picker;
/// while connected, it offers to stop casting.
class CastButton extends ConsumerWidget {
  const CastButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final castState = ref.watch(castControllerProvider);

    return IconButton(
      tooltip: castState.isConnected ? 'Casting to ${castState.connectedDeviceName ?? 'device'}' : 'Cast to device',
      onPressed: () => castState.isConnected ? _showDisconnectSheet(context, ref) : _showDevicePicker(context, ref),
      icon: Icon(
        castState.isConnected ? Icons.cast_connected_rounded : Icons.cast_rounded,
        color: castState.isConnected ? AppColors.accentGold : null,
      ),
    );
  }

  void _showDevicePicker(BuildContext context, WidgetRef ref) {
    ref.read(castControllerProvider.notifier).startDiscovery();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => Consumer(
        builder: (consumerContext, sheetRef, _) {
          final devices = sheetRef.watch(castControllerProvider.select((s) => s.devices));
          return _CastSheetShell(
            icon: Icons.cast_rounded,
            title: 'Cast to device',
            subtitle: 'Play this Surah\'s recitation on your TV',
            child: devices.isEmpty
                ? const _SearchingState()
                : Column(
                    children: [
                      for (final device in devices)
                        _DeviceTile(
                          name: device.friendlyName,
                          modelName: device.modelName,
                          onTap: () {
                            sheetRef.read(audioPlayerControllerProvider.notifier).castTo(device);
                            Navigator.of(sheetContext).pop();
                          },
                        ),
                    ],
                  ),
          );
        },
      ),
    ).whenComplete(() => ref.read(castControllerProvider.notifier).stopDiscovery());
  }

  void _showDisconnectSheet(BuildContext context, WidgetRef ref) {
    final deviceName = ref.read(castControllerProvider).connectedDeviceName;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) => _CastSheetShell(
        icon: Icons.cast_connected_rounded,
        title: deviceName ?? 'Connected device',
        subtitle: 'Now casting to this device',
        iconColor: AppColors.accentGold,
        child: SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: const BorderSide(color: AppColors.error),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            onPressed: () {
              ref.read(audioPlayerControllerProvider.notifier).stopCasting();
              Navigator.of(sheetContext).pop();
            },
            icon: const Icon(Icons.stop_circle_outlined, size: 20),
            label: const Text('Stop casting'),
          ),
        ),
      ),
    );
  }
}

/// Shared rounded-sheet chrome (drag handle, icon badge, title/subtitle) for
/// both the device picker and the "connected" sheet.
class _CastSheetShell extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color? iconColor;
  final Widget child;

  const _CastSheetShell({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 24, offset: const Offset(0, -4)),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: (iconColor ?? AppColors.primary).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: iconColor ?? AppColors.primary, size: 22),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchingState extends StatelessWidget {
  const _SearchingState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: [
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColors.primary),
          ),
          const SizedBox(height: 16),
          Text(
            'Searching for devices on your network…',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline),
          ),
          const SizedBox(height: 6),
          Text(
            'Make sure your TV and phone share the same Wi-Fi',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
          ),
        ],
      ),
    );
  }
}

class _DeviceTile extends StatelessWidget {
  final String name;
  final String? modelName;
  final VoidCallback onTap;

  const _DeviceTile({required this.name, required this.modelName, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.tv_rounded, size: 20, color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                    if (modelName != null)
                      Text(
                        modelName!,
                        style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: theme.colorScheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}
