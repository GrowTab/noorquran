import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/settings_providers.dart';

/// Opens the pick-photo flow (gallery/camera/remove), gates any newly picked
/// photo behind an explicit content-guideline confirmation (this app has no
/// backend/moderation service, so there is no automated content check), then
/// copies the chosen image into local app storage and saves its path via
/// [settingsNotifierProvider] so every screen reflects it immediately.
Future<void> showProfilePicturePicker(BuildContext context, WidgetRef ref) async {
  final hasPhoto = ref.read(settingsNotifierProvider).profileImagePath != null;

  final action = await showModalBottomSheet<_PhotoAction>(
    context: context,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: AppSpacing.sm),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Choose from Gallery'),
            onTap: () => Navigator.pop(sheetContext, _PhotoAction.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Take Photo'),
            onTap: () => Navigator.pop(sheetContext, _PhotoAction.camera),
          ),
          if (hasPhoto)
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              title: const Text('Remove Photo', style: TextStyle(color: AppColors.error)),
              onTap: () => Navigator.pop(sheetContext, _PhotoAction.remove),
            ),
          const SizedBox(height: AppSpacing.sm),
        ],
      ),
    ),
  );

  if (action == null || !context.mounted) return;

  if (action == _PhotoAction.remove) {
    await ref.read(settingsNotifierProvider.notifier).removeProfileImage();
    return;
  }

  final picker = ImagePicker();
  final picked = await picker.pickImage(
    source: action == _PhotoAction.camera ? ImageSource.camera : ImageSource.gallery,
    maxWidth: 1024,
    maxHeight: 1024,
    imageQuality: 85,
  );
  if (picked == null || !context.mounted) return;

  final confirmed = await _showGuidelineGate(context);
  if (confirmed != true || !context.mounted) return;

  final savedPath = await _copyToAppStorage(picked);
  await ref.read(settingsNotifierProvider.notifier).setProfileImagePath(savedPath);
}

enum _PhotoAction { gallery, camera, remove }

Future<bool?> _showGuidelineGate(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Photo Guidelines'),
      content: const Text(
        'As an Islamic app, profile photos must not contain nudity, violence, or otherwise offensive or vulgar content. '
        'By continuing, you confirm this photo follows these guidelines.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
        FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('I Confirm')),
      ],
    ),
  );
}

Future<String> _copyToAppStorage(XFile picked) async {
  final dir = await getApplicationDocumentsDirectory();
  final extension = picked.name.contains('.') ? picked.name.split('.').last : 'jpg';
  final destination = '${dir.path}/profile_picture.$extension';

  // Clear any previous profile image file under a different extension so
  // stale files don't accumulate.
  for (final ext in ['jpg', 'jpeg', 'png', 'heic']) {
    final f = File('${dir.path}/profile_picture.$ext');
    if (await f.exists() && f.path != destination) await f.delete();
  }

  final bytes = await picked.readAsBytes();
  final file = File(destination);
  await file.writeAsBytes(bytes, flush: true);
  return destination;
}

/// Circular avatar showing the user's local profile photo, or a fallback
/// icon when none is set.
class ProfileAvatar extends StatelessWidget {
  final String? imagePath;
  final double size;

  const ProfileAvatar({super.key, required this.imagePath, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (path != null && File(path).existsSync()) {
      return CircleAvatar(radius: size / 2, backgroundImage: FileImage(File(path)));
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.primary.withValues(alpha: 0.1)),
      child: Icon(Icons.person_rounded, color: AppColors.primary, size: size * 0.55),
    );
  }
}
