/// Exceptions thrown by data sources (remote/local). These are caught by
/// repositories and converted into [Failure]s for the domain layer.
class ServerException implements Exception {
  final String message;
  const ServerException([this.message = 'Something went wrong on the server.']);
}

class CacheException implements Exception {
  final String message;
  const CacheException([this.message = 'No cached data available.']);
}

class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'No internet connection.']);
}

class ParsingException implements Exception {
  final String message;
  const ParsingException([this.message = 'Failed to parse response data.']);
}
