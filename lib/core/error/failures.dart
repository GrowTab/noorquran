import 'package:equatable/equatable.dart';

/// Failures are the domain-layer representation of errors. Repositories
/// return `Either<Failure, T>` so use cases never deal with raw exceptions.
abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong on the server.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'No cached data available.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection.']);
}

class ParsingFailure extends Failure {
  const ParsingFailure([super.message = 'Failed to parse response data.']);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'An unexpected error occurred.']);
}

class MicrophonePermissionFailure extends Failure {
  const MicrophonePermissionFailure([super.message = 'Microphone permission was denied.']);
}

class SpeechRecognitionUnavailableFailure extends Failure {
  const SpeechRecognitionUnavailableFailure([super.message = 'Speech recognition is not available on this device.']);
}
