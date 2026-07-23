import 'package:flutter/material.dart';

import 'voice_overlay.dart';

/// Global voice-command entry point, available from every tab. Tap for a
/// single push-to-talk command; long-press to start continuous listening
/// (auto-restarts after each command until the user taps Stop).
class MicFab extends StatelessWidget {
  const MicFab({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => VoiceOverlay.show(context, continuous: true),
      child: FloatingActionButton(
        heroTag: 'voiceNavigationMicFab',
        onPressed: () => VoiceOverlay.show(context),
        child: const Icon(Icons.mic),
      ),
    );
  }
}
