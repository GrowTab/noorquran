import 'package:equatable/equatable.dart';

class RecognizedCommandResult extends Equatable {
  final bool success;
  final String message;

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
