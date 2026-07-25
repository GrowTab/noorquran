Future<T> retryWithBackoff<T>(
  Future<T> Function() action, {
  int maxAttempts = 5,
  Duration initialDelay = const Duration(seconds: 1),
  Duration maxDelay = const Duration(seconds: 16),
  bool Function(Object error)? retryIf,
}) async {
  var attempt = 0;
  var delay = initialDelay;

  while (true) {
    attempt++;
    try {
      return await action();
    } catch (error) {
      final shouldRetry = retryIf?.call(error) ?? true;
      if (attempt >= maxAttempts || !shouldRetry) rethrow;
      await Future<void>.delayed(delay);
      delay = delay * 2 > maxDelay ? maxDelay : delay * 2;
    }
  }
}
