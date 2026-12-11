import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/voice_command.dart';
import '../../domain/entities/voice_locale.dart';
import '../../domain/entities/voice_recognition_state.dart';
import '../providers/voice_command_history_providers.dart';
import '../providers/voice_locale_provider.dart';
import '../providers/voice_navigation_controller.dart';
import '../services/voice_command_executor.dart';
import 'command_suggestion_chips.dart';

class VoiceOverlay extends ConsumerStatefulWidget {
  final bool continuous;

  /// The screen that opened the sheet. Navigation commands run against this
  /// context, not the sheet's own, so a page pushed by a command goes on top of
  /// the sheet instead of being tied to it.
  final BuildContext? hostContext;

  const VoiceOverlay({super.key, required this.continuous, this.hostContext});

  static Future<void> show(BuildContext context, {bool continuous = false}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => VoiceOverlay(continuous: continuous, hostContext: context),
    );
  }

  @override
  ConsumerState<VoiceOverlay> createState() => _VoiceOverlayState();
}

class _VoiceOverlayState extends ConsumerState<VoiceOverlay> {
  static const _executor = VoiceCommandExecutor();
  bool _handledCurrentCommand = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(voiceNavigationControllerProvider.notifier).startListening(continuous: widget.continuous);
    });
  }

  @override
  void dispose() {
    ref.read(voiceNavigationControllerProvider.notifier).stopListening();
    super.dispose();
  }

  Future<void> _handleCommand(VoiceRecognitionState state) async {
    final command = state.lastCommand;
    if (command == null || _handledCurrentCommand) return;
    _handledCurrentCommand = true;

    final history = ref.read(voiceCommandHistoryProvider.notifier);
    final controller = ref.read(voiceNavigationControllerProvider.notifier);
    // "Go back" must act on the page under this sheet, so close the sheet first.
    if (command.type == VoiceCommandType.goBack) _dismissSheet();
    final host = widget.hostContext;
    final execContext = (host != null && host.mounted) ? host : context;
    final result = await _executor.execute(command, context: execContext, ref: ref);
    history.record(rawText: command.rawText, type: command.type);
    if (!mounted) return;
    await controller.completeExecution(result);
  }

  /// Closes only this sheet. A plain pop would close whatever page a voice
  /// command had just opened on top of it.
  void _dismissSheet() {
    final route = ModalRoute.of(context);
    if (route == null || !route.isActive) return;
    final navigator = Navigator.of(context);
    if (route.isCurrent) {
      navigator.pop();
    } else {
      navigator.removeRoute(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<VoiceRecognitionState>(voiceNavigationControllerProvider, (previous, next) {
      if (next.status == VoiceListeningStatus.listening) {
        _handledCurrentCommand = false;
      }
      if (next.status == VoiceListeningStatus.processing) {
        _handleCommand(next);
      }
      if ((next.status == VoiceListeningStatus.success || next.status == VoiceListeningStatus.error) &&
          !next.continuousMode &&
          next.suggestions.isEmpty) {
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) _dismissSheet();
        });
      }
    });

    final state = ref.watch(voiceNavigationControllerProvider);
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _MicIndicator(status: state.status),
            const SizedBox(height: 20),
            Text(_statusLabel(state), style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            if (state.partialText.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                state.partialText,
                style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
            if (state.feedbackMessage.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                state.feedbackMessage,
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
            if (state.suggestions.isNotEmpty) ...[
              const SizedBox(height: 16),
              CommandSuggestionChips(
                suggestions: state.suggestions,
                onSelected: (suggestion) {
                  ref.read(voiceNavigationControllerProvider.notifier).reset();
                  Navigator.of(context).pop();
                },
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _LocaleSelector(),
                const SizedBox(width: 16),
                if (state.isBusy)
                  OutlinedButton.icon(
                    onPressed: () => ref.read(voiceNavigationControllerProvider.notifier).stopListening(),
                    icon: const Icon(Icons.stop),
                    label: const Text('Stop'),
                  )
                else
                  FilledButton.icon(
                    onPressed: () =>
                        ref.read(voiceNavigationControllerProvider.notifier).startListening(continuous: widget.continuous),
                    icon: const Icon(Icons.mic),
                    label: const Text('Try again'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(VoiceRecognitionState state) {
    return switch (state.status) {
      VoiceListeningStatus.idle => 'Tap the mic and speak a command',
      VoiceListeningStatus.listening => 'Listening...',
      VoiceListeningStatus.processing => 'Processing...',
      VoiceListeningStatus.success => state.feedbackMessage.isEmpty ? 'Done.' : state.feedbackMessage,
      VoiceListeningStatus.error => _errorLabel(state),
    };
  }

  String _errorLabel(VoiceRecognitionState state) {
    return switch (state.errorReason) {
      VoiceErrorReason.permissionDenied => 'Microphone permission was denied.',
      VoiceErrorReason.microphoneUnavailable => 'Microphone is unavailable.',
      VoiceErrorReason.recognitionTimeout => "I didn't hear anything. Please try again.",
      VoiceErrorReason.networkUnavailable => 'No internet connection.',
      VoiceErrorReason.lowConfidence => 'Did you mean one of these?',
      VoiceErrorReason.unknownCommand || VoiceErrorReason.none => "I didn't understand that. Please try again.",
    };
  }
}

class _MicIndicator extends StatelessWidget {
  final VoiceListeningStatus status;

  const _MicIndicator({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (status) {
      VoiceListeningStatus.error => theme.colorScheme.error,
      VoiceListeningStatus.success => theme.colorScheme.primary,
      _ => theme.colorScheme.primary,
    };

    final icon = CircleAvatar(
      radius: 40,
      backgroundColor: color.withValues(alpha: 0.15),
      child: Icon(
        switch (status) {
          VoiceListeningStatus.error => Icons.mic_off,
          VoiceListeningStatus.success => Icons.check,
          _ => Icons.mic,
        },
        color: color,
        size: 36,
      ),
    );

    if (status != VoiceListeningStatus.listening) return icon;

    return icon
        .animate(onPlay: (controller) => controller.repeat(reverse: true))
        .scaleXY(begin: 1.0, end: 1.15, duration: 600.ms, curve: Curves.easeInOut);
  }
}

class _LocaleSelector extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(voiceLocaleProvider);
    return DropdownButton<VoiceLocale>(
      value: locale,
      underline: const SizedBox.shrink(),
      items: [
        for (final l in VoiceLocale.values) DropdownMenuItem(value: l, child: Text(l.displayName)),
      ],
      onChanged: (value) {
        if (value != null) ref.read(voiceLocaleProvider.notifier).state = value;
      },
    );
  }
}
