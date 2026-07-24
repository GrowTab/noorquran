import 'package:flutter/material.dart';

import 'voice_overlay.dart';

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
