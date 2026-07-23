import 'package:equatable/equatable.dart';

/// Outcome of executing a parsed [VoiceCommand], carrying whatever feedback
/// should be spoken/shown back to the user.
class RecognizedCommandResult extends Equatable {
  final bool success;
  final String message;

  /// Up to 3 "Did you mean..." alternatives, populated only when the
  /// command couldn't be confidently resolved.
  final List<String> suggestions;

  const RecognizedCommandResult({
    required this.success,
    required this.message,
    this.suggestions = const [],
  });

  const RecognizedCommandResult.unsupported(this.message)
      : success = false,
        suggestions = const [];

  @override
  List<Object?> get props => [success, message, suggestions];
}
